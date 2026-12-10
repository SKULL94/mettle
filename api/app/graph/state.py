from typing import Any, Literal, NotRequired, TypedDict

Round = Literal["interview", "coding"]


class Turn(TypedDict):
    question_id: str
    question: str
    answer: str
    index: int
    kind: str
    reason: str | None
    score: dict[str, Any]
    topic: str
    details: NotRequired[dict[str, Any]]


class PendingQuestion(TypedDict):
    question_id: str
    text: str
    index: int
    total: int
    kind: str
    reason: str | None
    topic: str
    must_cover: list[str]
    strong_answer: str
    coding: NotRequired[dict[str, Any]]


def question_event(pending: PendingQuestion) -> dict[str, Any]:
    """The question as it is sent to the app, without its answer key."""
    event: dict[str, Any] = {
        "question_id": pending["question_id"],
        "text": pending["text"],
        "index": pending["index"],
        "total": pending["total"],
        "kind": pending["kind"],
        "reason": pending["reason"],
    }
    if "coding" in pending:
        event["coding"] = pending["coding"]
    return event


class InterviewState(TypedDict, total=False):
    session_id: str
    user_id: str
    round: Round
    topic: str
    topic_plan: list[str]
    coding_questions: list[dict[str, Any]]
    difficulty: str
    question_total: int
    questions_remaining: int
    asked_count: int
    follow_up_depth: int
    follow_up_reason: str | None
    follow_up_points: list[str]
    follow_up_lines: list[int] | None
    probe: bool
    last_answer: str
    last_explanation: str
    last_is_code: bool
    history: list[Turn]
    pending: PendingQuestion | None
    scorecard: dict[str, Any] | None


def initial_state(
    session_id: str,
    user_id: str,
    topic: str,
    difficulty: str,
    question_total: int,
    topic_plan: list[str] | None = None,
    round: Round = "interview",
    coding_questions: list[dict[str, Any]] | None = None,
) -> InterviewState:
    return InterviewState(
        session_id=session_id,
        user_id=user_id,
        round=round,
        topic=topic,
        topic_plan=list(topic_plan or []),
        coding_questions=list(coding_questions or []),
        difficulty=difficulty,
        question_total=question_total,
        questions_remaining=question_total,
        asked_count=0,
        follow_up_depth=0,
        follow_up_reason=None,
        follow_up_points=[],
        follow_up_lines=None,
        probe=False,
        last_answer="",
        last_explanation="",
        last_is_code=False,
        history=[],
        pending=None,
        scorecard=None,
    )
