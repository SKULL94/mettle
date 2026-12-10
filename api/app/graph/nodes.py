import asyncio
import logging
import random
from typing import Any

from langgraph.types import interrupt

from ..data.catalog import BankQuestion, Seed, Topic, resolve
from ..providers.base import CODING_DIMENSIONS, DIMENSIONS, GradeRequest, QuestionRequest, TurnScore
from ..providers.factory import get_provider
from ..session import bus
from ..store import referrals, results
from . import coding
from .rubric import MAX_FOLLOW_UP_DEPTH, WEAK_DIMENSION_THRESHOLD
from .scoring import apply_answer_key, unanswered
from .state import InterviewState, PendingQuestion, Turn, question_event

log = logging.getLogger("mettle.graph")

SCRIPTED_WORD_DELAY = 0.02


Planned = BankQuestion | Seed


def question_plan(topic: Topic, session_id: str) -> list[Planned]:
    """The session's sequence of curated questions: bank and seeds, mixed.

    Each source is shuffled, then the two alternate, starting from a random one,
    so even a 3-question session gets both kinds. When one source runs out the
    other fills the rest. Seeded by the session id, so the plan is the same every
    time the graph re-runs a node for that session.
    """
    rng = random.Random(f"{session_id}:plan")
    bank: list[Planned] = list(topic.questions)
    seeds: list[Planned] = list(topic.seeds)
    rng.shuffle(bank)
    rng.shuffle(seeds)

    sources = [bank, seeds]
    if random.Random(f"{session_id}:start").random() < 0.5:
        sources.reverse()

    plan: list[Planned] = []
    while sources[0] or sources[1]:
        for source in sources:
            if source:
                plan.append(source.pop())
    return plan


def planned_question(topic: Topic, session_id: str, asked_count: int) -> Planned | None:
    plan = question_plan(topic, session_id)
    return plan[asked_count] if asked_count < len(plan) else None


async def _stream_scripted(session_id: str, text: str) -> str:
    for position, word in enumerate(text.split()):
        await bus.emit(
            session_id,
            "question.delta",
            {"text": word if position == 0 else f" {word}"},
        )
        await asyncio.sleep(SCRIPTED_WORD_DELAY)
    return text


async def _stream_generated(session_id: str, request: QuestionRequest) -> str:
    pieces: list[str] = []
    async for piece in get_provider().stream_question(request):
        pieces.append(piece)
        await bus.emit(session_id, "question.delta", {"text": piece})
    return "".join(pieces)


SKIPPED_NOTE = "Skipped, so this question was not scored."


def skipped_score(pending: PendingQuestion) -> TurnScore:
    points = list(pending.get("must_cover") or [])
    return TurnScore(
        correctness=0,
        depth=0,
        clarity=0,
        structure=0,
        missing=points,
        notes=SKIPPED_NOTE,
        key_points=unanswered(points),
    )


def should_probe(score: TurnScore, answer: str, follow_up_depth: int) -> bool:
    if follow_up_depth >= MAX_FOLLOW_UP_DEPTH:
        return False
    if not answer.strip():
        return False
    if score.is_non_answer:
        return False
    return score.weakest_substantive <= WEAK_DIMENSION_THRESHOLD


def question_topic(state: InterviewState) -> str:
    plan = state.get("topic_plan") or []
    if not plan:
        return state["topic"]
    return plan[state["asked_count"] % len(plan)]


async def plan_interview(state: InterviewState) -> dict[str, Any]:
    return {"questions_remaining": state["question_total"]}


async def ask_question(state: InterviewState) -> dict[str, Any]:
    if state.get("round") == "coding":
        return await coding.ask_question(state)

    session_id = state["session_id"]
    is_follow_up = state["follow_up_depth"] > 0
    index = state["asked_count"] + 1
    total = state["question_total"]
    kind = "follow_up" if is_follow_up else "initial"
    reason = state["follow_up_reason"] if is_follow_up else None

    await bus.emit(
        session_id,
        "turn.started",
        {
            "index": index,
            "total": total,
            "kind": kind,
            "reason": reason,
            "topic": question_topic(state),
        },
    )

    level, topic = resolve(question_topic(state))
    previous = state["history"][-1] if state["history"] else None
    planned = None if is_follow_up else planned_question(topic, session_id, state["asked_count"])
    scripted = planned if isinstance(planned, BankQuestion) else None
    seed = planned if isinstance(planned, Seed) else None
    request = QuestionRequest(
        topic=topic.id,
        topic_label=topic.label,
        topic_covers=topic.covers,
        difficulty=level.id,
        seniority=level.seniority,
        difficulty_brief=level.brief,
        index=index,
        total=total,
        is_follow_up=is_follow_up,
        weak_dimension=reason,
        previous_question=previous["question"] if previous else None,
        previous_answer=previous["answer"] if previous else None,
        missed_points=list(state.get("follow_up_points") or []) if is_follow_up else [],
        asked=[turn["question"] for turn in state["history"]],
        seed_scenario=seed.scenario if seed else None,
        seed_probes=seed.probes if seed else None,
        seed_must_cover=seed.must_cover if seed else [],
    )

    # Curated questions are asked word for word; the model writes a question
    # only for follow-ups, or a seed with no question, or once the topic's
    # curated questions run out.
    verbatim = scripted.text if scripted is not None else seed.question if seed is not None else ""
    text = (
        await _stream_scripted(session_id, verbatim)
        if verbatim
        else await _stream_generated(session_id, request)
    )

    # The answer key belongs to whichever source the question came from: the
    # bank question asked word for word, or the seed the model retold.
    if scripted is not None:
        key_points, strong_answer = scripted.key_points, scripted.strong_answer
    elif seed is not None:
        key_points, strong_answer = seed.must_cover, seed.strong_answer
    else:
        key_points, strong_answer = [], ""

    question_id = f"q-{state['asked_count']}-{state['follow_up_depth']}"

    pending = PendingQuestion(
        question_id=question_id,
        text=text,
        index=index,
        total=total,
        kind=kind,
        reason=reason,
        topic=topic.id,
        must_cover=list(key_points),
        strong_answer=strong_answer,
    )

    await bus.emit(session_id, "question.done", question_event(pending))

    return {"pending": pending}


async def await_answer(state: InterviewState) -> dict[str, Any]:
    pending = state["pending"]
    answer = interrupt({"question_id": pending["question_id"] if pending else None})
    if isinstance(answer, dict):
        return {
            "last_answer": str(answer.get("answer") or ""),
            "last_explanation": str(answer.get("explanation") or ""),
            "last_is_code": bool(answer.get("is_code")),
        }
    return {
        "last_answer": answer if isinstance(answer, str) else "",
        "last_explanation": "",
        "last_is_code": False,
    }


async def grade_answer(state: InterviewState) -> dict[str, Any]:
    if state.get("round") == "coding":
        return await coding.grade_answer(state)

    session_id = state["session_id"]
    pending = state["pending"]
    if pending is None:
        return {}

    await bus.emit(session_id, "grade.started", {})

    points = list(pending.get("must_cover") or [])
    if not state["last_answer"].strip():
        score = skipped_score(pending)
    else:
        level, topic = resolve(pending.get("topic") or state["topic"])
        graded = await get_provider().grade(
            GradeRequest(
                topic_label=topic.label,
                difficulty=level.id,
                seniority=level.seniority,
                question=pending["text"],
                answer=state["last_answer"],
                must_cover=points,
            )
        )
        score = apply_answer_key(graded, points)
    score = score.model_copy(update={"strong_answer": pending.get("strong_answer") or ""})

    await bus.emit(
        session_id,
        "grade.done",
        {
            "correctness": score.correctness,
            "depth": score.depth,
            "clarity": score.clarity,
            "structure": score.structure,
            "missing": score.missing,
            "notes": score.notes,
            "key_points": [item.model_dump() for item in score.key_points],
            "strong_answer": score.strong_answer,
        },
    )

    turn = Turn(
        question_id=pending["question_id"],
        question=pending["text"],
        answer=state["last_answer"],
        index=pending["index"],
        kind=pending["kind"],
        reason=pending["reason"],
        score=score.model_dump(),
        topic=pending.get("topic") or state["topic"],
    )

    probe = should_probe(score, state["last_answer"], state["follow_up_depth"])
    history = [*state["history"], turn]

    if probe:
        missed = [item.text for item in score.key_points if item.status != "covered"]
        return {
            "history": history,
            "pending": None,
            "probe": True,
            "follow_up_depth": state["follow_up_depth"] + 1,
            "follow_up_reason": score.weakest_substantive_dimension,
            # A follow-up has no key of its own, so a second follow-up keeps
            # aiming at what the original question's answer missed.
            "follow_up_points": missed or list(state.get("follow_up_points") or []),
        }

    asked_count = state["asked_count"] + 1
    return {
        "history": history,
        "pending": None,
        "probe": False,
        "follow_up_depth": 0,
        "follow_up_reason": None,
        "follow_up_points": [],
        "asked_count": asked_count,
        "questions_remaining": max(state["question_total"] - asked_count, 0),
    }


async def _persist(scorecard: dict[str, Any], state: InterviewState) -> None:
    try:
        await results.save(
            scorecard,
            user_id=state.get("user_id") or "",
            question_total=state["question_total"],
            round=state.get("round") or "interview",
        )
    except Exception:
        log.exception("could not persist session=%s", state["session_id"])
        return

    await referrals.settle_quietly(state.get("user_id") or "")


async def summarize(state: InterviewState) -> dict[str, Any]:
    history = state["history"]
    is_coding = state.get("round") == "coding"
    names = CODING_DIMENSIONS if is_coding else DIMENSIONS
    scored = (
        coding.scored_turns(history)
        if is_coding
        else [turn["score"] for turn in history if turn.get("score")]
    )

    def mean(dimension: str) -> int:
        if not scored:
            return 0
        return round(sum(int(s[dimension]) for s in scored) / len(scored))

    dimensions = {name: mean(name) for name in names}
    total = sum(dimensions.values())
    overall = round(total / (len(names) * 5) * 100)

    missing: list[str] = []
    for item in scored:
        for entry in item.get("missing", []):
            if entry not in missing:
                missing.append(entry)

    scorecard = {
        "session_id": state["session_id"],
        "topic": state["topic"],
        "difficulty": state["difficulty"],
        "overall": overall,
        "dimensions": dimensions,
        "missing": missing,
        "turns": history,
    }

    await _persist(scorecard, state)

    await bus.emit(
        state["session_id"],
        "session.done",
        {"scorecard_url": f"/v1/sessions/{state['session_id']}/scorecard"},
    )

    return {"scorecard": scorecard}
