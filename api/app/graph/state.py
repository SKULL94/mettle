from typing import Any, TypedDict


class Turn(TypedDict):
    question_id: str
    question: str
    answer: str
    index: int
    kind: str
    reason: str | None
    score: dict[str, Any]


class PendingQuestion(TypedDict):
    question_id: str
    text: str
    index: int
    total: int
    kind: str
    reason: str | None
    must_cover: list[str]
    strong_answer: str


class InterviewState(TypedDict, total=False):
    session_id: str
    user_id: str
    topic: str
    difficulty: str
    question_total: int
    questions_remaining: int
    asked_count: int
    follow_up_depth: int
    follow_up_reason: str | None
    follow_up_points: list[str]
    probe: bool
    last_answer: str
    history: list[Turn]
    pending: PendingQuestion | None
    scorecard: dict[str, Any] | None


def initial_state(
    session_id: str,
    user_id: str,
    topic: str,
    difficulty: str,
    question_total: int,
) -> InterviewState:
    return InterviewState(
        session_id=session_id,
        user_id=user_id,
        topic=topic,
        difficulty=difficulty,
        question_total=question_total,
        questions_remaining=question_total,
        asked_count=0,
        follow_up_depth=0,
        follow_up_reason=None,
        follow_up_points=[],
        probe=False,
        last_answer="",
        history=[],
        pending=None,
        scorecard=None,
    )
