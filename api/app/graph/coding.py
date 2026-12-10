"""The coding round's own steps. The interview's are in nodes.py."""

from typing import Any

from ..data.catalog import DIFFICULTY_ORDER, catalog
from ..providers.base import (
    CodeFollowUpRequest,
    CodeGradeRequest,
    CodeScore,
    KeyPointResult,
)
from ..providers.factory import get_provider
from ..session import bus
from .rubric import MAX_FOLLOW_UP_DEPTH
from .scoring import apply_answer_key, correctness_from, matched, unanswered
from .state import InterviewState, PendingQuestion, Turn, question_event

SKIPPED_NOTE = "Skipped, so this question was not scored."


def _seniority(level: str) -> str:
    return catalog()[DIFFICULTY_ORDER.index(level)].seniority


async def ask_question(state: InterviewState) -> dict[str, Any]:
    is_follow_up = state["follow_up_depth"] > 0
    index = state["asked_count"] + 1
    question = state["coding_questions"][state["asked_count"]]
    reason = state["follow_up_reason"] if is_follow_up else None

    await bus.emit(
        state["session_id"],
        "turn.started",
        {
            "index": index,
            "total": state["question_total"],
            "kind": "follow_up" if is_follow_up else "initial",
            "reason": reason,
            "topic": question["topic"],
        },
    )

    coding = dict(question["public"])
    text = question["title"]
    if is_follow_up:
        original = _original(state["history"])
        coding["submitted_code"] = original["answer"]
        coding["highlight"] = state.get("follow_up_lines")
        text = await _stream_follow_up(state)

    pending = PendingQuestion(
        question_id=f"q-{state['asked_count']}-{state['follow_up_depth']}",
        text=text,
        index=index,
        total=state["question_total"],
        kind="follow_up" if is_follow_up else "initial",
        reason=reason,
        topic=question["topic"],
        must_cover=list(state["follow_up_points"] if is_follow_up else question["must_cover"]),
        strong_answer="" if is_follow_up else question["strong_answer"],
        coding=coding,
    )
    await bus.emit(state["session_id"], "question.done", question_event(pending))
    return {"pending": pending}


async def _stream_follow_up(state: InterviewState) -> str:
    question = state["coding_questions"][state["asked_count"]]
    asked = [
        turn for turn in state["history"] if turn["index"] == state["asked_count"] + 1
    ]
    request = CodeFollowUpRequest(
        seniority=_seniority(state["difficulty"]),
        title=question["title"],
        description=question["public"]["description"],
        code=_original(state["history"])["answer"],
        lines=state.get("follow_up_lines"),
        weak_dimension=state["follow_up_reason"] or "",
        points=state["follow_up_points"],
        ideas=question["follow_up_ideas"],
        earlier=[(turn["question"], turn["answer"]) for turn in asked[1:]],
    )

    pieces: list[str] = []
    async for piece in get_provider().stream_code_follow_up(request):
        pieces.append(piece)
        await bus.emit(state["session_id"], "question.delta", {"text": piece})
    return "".join(pieces)


async def grade_answer(state: InterviewState) -> dict[str, Any]:
    pending = state["pending"]
    if pending is None:
        return {}

    await bus.emit(state["session_id"], "grade.started", {})
    if pending["kind"] == "follow_up":
        return await _grade_follow_up(state, pending)
    return await _grade_code(state, pending)


async def _grade_code(state: InterviewState, pending: PendingQuestion) -> dict[str, Any]:
    question = state["coding_questions"][state["asked_count"]]
    points = pending["must_cover"]
    code = state["last_answer"]
    explanation = state.get("last_explanation") or ""
    skipped = not code.strip()

    if skipped:
        score = CodeScore(
            correctness=0,
            edge_cases=0,
            readability=0,
            flutter_idioms=0,
            missing=points,
            notes=SKIPPED_NOTE,
            key_points=unanswered(points),
        )
    else:
        graded = await get_provider().grade_code(
            CodeGradeRequest(
                **question["public"],
                seniority=_seniority(state["difficulty"]),
                code=code,
                explanation=explanation,
                must_cover=points,
            )
        )
        score = apply_answer_key(graded, points)
        if _lacks_explanation(question, explanation):
            score = score.model_copy(update={"correctness": max(score.correctness - 1, 1)})

    lines = _valid_lines(score.follow_up_lines, code)
    comments = [
        comment.model_dump()
        if _line_exists(comment.line, code)
        else {**comment.model_dump(), "line": 0}
        for comment in score.comments
    ]
    score = score.model_copy(update={"strong_answer": pending["strong_answer"]})
    dumped = score.model_dump(exclude={"comments", "follow_up_lines"})

    turn = _turn(
        pending,
        code,
        dumped,
        details={
            "question": question["public"],
            "explanation": explanation,
            "is_code": True,
            "summary": score.notes,
            "comments": comments,
        },
    )
    missed = [item.text for item in score.key_points if item.status == "missed"]
    return await _move_on(
        state,
        history=[*state["history"], turn],
        missed=[] if skipped or score.is_non_answer else missed,
        reason=score.weakest_dimension,
        lines=lines,
    )


async def _grade_follow_up(state: InterviewState, pending: PendingQuestion) -> dict[str, Any]:
    question = state["coding_questions"][state["asked_count"]]
    points = pending["must_cover"]
    answer = state["last_answer"]
    is_code = bool(state.get("last_is_code"))
    results: list[KeyPointResult] = unanswered(points)
    summary = SKIPPED_NOTE

    if answer.strip():
        graded = await get_provider().grade_code_follow_up(
            CodeFollowUpRequest(
                seniority=_seniority(state["difficulty"]),
                title=question["title"],
                description=question["public"]["description"],
                code=_original(state["history"])["answer"],
                points=points,
                question=pending["text"],
                answer=answer,
                answer_is_code=is_code,
            )
        )
        results = matched(graded.key_points, points) or results
        summary = graded.summary

    history = _credit(state["history"], results, question)
    turn = _turn(
        pending,
        answer,
        {"key_points": [item.model_dump() for item in results], "missing": []},
        details={"is_code": is_code, "summary": summary},
    )
    missed = [item.text for item in results if item.status == "missed"]
    return await _move_on(
        state,
        history=[*history, turn],
        missed=missed if answer.strip() else [],
        reason=state["follow_up_reason"],
        lines=state.get("follow_up_lines"),
    )


def _credit(
    history: list[Turn], results: list[KeyPointResult], question: dict[str, Any]
) -> list[Turn]:
    """Adds what a follow-up answer showed to the question it was about."""
    original = _original(history)
    score = original["score"]
    earned = {item.text: item for item in results if item.status != "missed"}

    points = [
        {
            **point,
            "status": earned[point["text"]].status,
            "evidence": earned[point["text"]].evidence,
            "from_follow_up": True,
        }
        if point["status"] == "missed" and point["text"] in earned
        else point
        for point in score["key_points"]
    ]
    if points == score["key_points"]:
        return history

    merged = [KeyPointResult.model_validate(point) for point in points]
    correctness = correctness_from(merged, bool(score["factual_errors"]))
    if _lacks_explanation(question, original["details"]["explanation"]):
        correctness = max(correctness - 1, 1)

    updated = {
        **score,
        "key_points": points,
        "missing": [item.text for item in merged if item.status != "covered"],
        "correctness": max(correctness, score["correctness"]),
    }
    return [
        {**turn, "score": updated} if turn["question_id"] == original["question_id"] else turn
        for turn in history
    ]


async def _move_on(
    state: InterviewState,
    history: list[Turn],
    missed: list[str],
    reason: str | None,
    lines: list[int] | None,
) -> dict[str, Any]:
    # The answer key stays on the server until the round is over: a follow-up
    # about this question may be next.
    await bus.emit(state["session_id"], "grade.done", {})

    if missed and state["follow_up_depth"] < MAX_FOLLOW_UP_DEPTH:
        return {
            "history": history,
            "pending": None,
            "probe": True,
            "follow_up_depth": state["follow_up_depth"] + 1,
            "follow_up_reason": reason,
            "follow_up_points": missed,
            "follow_up_lines": lines,
        }

    asked_count = state["asked_count"] + 1
    return {
        "history": history,
        "pending": None,
        "probe": False,
        "follow_up_depth": 0,
        "follow_up_reason": None,
        "follow_up_points": [],
        "follow_up_lines": None,
        "asked_count": asked_count,
        "questions_remaining": max(state["question_total"] - asked_count, 0),
    }


def scored_turns(history: list[Turn]) -> list[dict[str, Any]]:
    """Follow-ups earn points for their question instead of a score of their own."""
    return [turn["score"] for turn in history if turn["kind"] == "initial"]


def _original(history: list[Turn]) -> Turn:
    original: Turn = next(turn for turn in reversed(history) if turn["kind"] == "initial")
    return original


def _turn(
    pending: PendingQuestion, answer: str, score: dict[str, Any], details: dict[str, Any]
) -> Turn:
    return Turn(
        question_id=pending["question_id"],
        question=pending["text"],
        answer=answer,
        index=pending["index"],
        kind=pending["kind"],
        reason=pending["reason"],
        score=score,
        topic=pending["topic"],
        details=details,
    )


def _lacks_explanation(question: dict[str, Any], explanation: str) -> bool:
    return question["public"]["type"] == "find_bug" and not explanation.strip()


def _line_exists(line: int, code: str) -> bool:
    return 1 <= line <= len(code.splitlines())


def _valid_lines(lines: tuple[int, int], code: str) -> list[int] | None:
    start, end = lines
    if start > end or not _line_exists(start, code) or not _line_exists(end, code):
        return None
    return [start, end]

