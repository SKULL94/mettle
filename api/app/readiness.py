"""How interview-ready a user is at one level. Only rules here, no database."""

import math
from collections.abc import Sequence
from dataclasses import dataclass, field
from datetime import datetime
from typing import Literal

State = Literal["not_started", "partial", "estimate", "final"]
Band = Literal["needs_work", "developing", "interview_ready"]
StepKind = Literal["theory", "coding", "practise_topic"]


@dataclass(frozen=True)
class Rules:
    theory_weight: float = 0.5
    coding_weight: float = 0.5
    window: int = 3
    final_min_sessions: int = 3
    developing_min: int = 40
    ready_min: int = 70


@dataclass(frozen=True)
class SessionScore:
    score: int | None
    completed_at: datetime
    topic_id: str | None = None


@dataclass(frozen=True)
class TopicRef:
    id: str
    name: str


@dataclass(frozen=True)
class TopicScore:
    id: str
    name: str
    last_score: int | None = None
    last_at: datetime | None = None


@dataclass(frozen=True)
class SideScore:
    score: int | None = None
    band: Band | None = None
    count: int = 0
    last_score: int | None = None
    last_at: datetime | None = None


@dataclass(frozen=True)
class NextStep:
    kind: StepKind
    topic_id: str | None = None
    topic_name: str | None = None


@dataclass(frozen=True)
class Readiness:
    state: State
    score: int | None
    band: Band | None
    theory: SideScore
    coding: SideScore
    total_sessions: int
    sessions_to_final: int
    next_step: NextStep
    weakest_topic: TopicScore | None
    topics: list[TopicScore] = field(default_factory=list)


def round_half_up(value: float) -> int:
    """Python's round() turns 82.5 into 82."""
    return math.floor(value + 0.5)


def band_for(score: int, rules: Rules) -> Band:
    if score < rules.developing_min:
        return "needs_work"
    if score < rules.ready_min:
        return "developing"
    return "interview_ready"


def compute(
    theory: Sequence[SessionScore],
    coding: Sequence[SessionScore],
    topics: Sequence[TopicRef],
    rules: Rules,
    *,
    coding_offered: bool = True,
) -> Readiness:
    """Scores one level from its sessions, which must be newest first."""
    theory = [item for item in theory if item.score is not None]
    coding = [item for item in coding if item.score is not None]
    theory_side = _side(theory, rules)
    coding_side = _side(coding, rules)
    by_topic = [_topic(topic, theory) for topic in topics]

    total = len(theory) + len(coding)
    missing = [side for side in (theory, coding) if not side]
    state = _state(len(missing), total, rules)

    score = None
    if theory_side.score is not None and coding_side.score is not None:
        score = round_half_up(
            theory_side.score * rules.theory_weight + coding_side.score * rules.coding_weight
        )

    return Readiness(
        state=state,
        score=score,
        band=band_for(score, rules) if score is not None else None,
        theory=theory_side,
        coding=coding_side,
        total_sessions=total,
        sessions_to_final=max(len(missing), rules.final_min_sessions - total),
        next_step=_next_step(theory_side.score, coding_side.score, by_topic, coding_offered),
        weakest_topic=_weakest(by_topic) if score is not None else None,
        topics=by_topic,
    )


def _side(sessions: Sequence[SessionScore], rules: Rules) -> SideScore:
    scores = [item.score for item in sessions if item.score is not None]
    if not scores:
        return SideScore()
    recent = scores[: rules.window]
    score = round_half_up(sum(recent) / len(recent))
    return SideScore(
        score=score,
        band=band_for(score, rules),
        count=len(scores),
        last_score=scores[0],
        last_at=sessions[0].completed_at,
    )


def _topic(topic: TopicRef, theory: Sequence[SessionScore]) -> TopicScore:
    last = next((item for item in theory if item.topic_id == topic.id), None)
    if last is None:
        return TopicScore(topic.id, topic.name)
    return TopicScore(topic.id, topic.name, last.score, last.completed_at)


def _state(missing: int, total: int, rules: Rules) -> State:
    if total == 0:
        return "not_started"
    if missing:
        return "partial"
    return "final" if total >= rules.final_min_sessions else "estimate"


def _weakest(topics: Sequence[TopicScore]) -> TopicScore | None:
    """The lowest last score, and the one practised longest ago on a tie."""
    tried = [
        (topic.last_score, topic.last_at, topic)
        for topic in topics
        if topic.last_score is not None and topic.last_at is not None
    ]
    return min(tried, key=lambda item: item[:2])[2] if tried else None


def _next_step(
    theory: int | None,
    coding: int | None,
    topics: Sequence[TopicScore],
    coding_offered: bool,
) -> NextStep:
    weakest = _weakest(topics)

    if theory is not None and (coding is None or coding < theory) and coding_offered:
        return NextStep("coding")
    if theory is not None and coding is not None and theory < coding and weakest:
        return NextStep("practise_topic", weakest.id, weakest.name)

    untried = next((topic for topic in topics if topic.last_score is None), None)
    target = untried or weakest
    return NextStep("theory", target.id, target.name) if target else NextStep("theory")
