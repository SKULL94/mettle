from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field

from ..readiness import Band, State, StepKind


class CreateSessionRequest(BaseModel):
    round: Literal["interview", "coding"] = "interview"
    topic: str = ""
    difficulty: str | None = None
    question_count: int = Field(default=5, ge=1, le=10)


class CreateSessionResponse(BaseModel):
    session_id: str
    first_turn_url: str


MAX_ANSWER_CHARS = 8000
MAX_EXPLANATION_CHARS = 1000


class AnswerRequest(BaseModel):
    turn_id: str
    answer: str = Field(default="", max_length=MAX_ANSWER_CHARS)
    explanation: str = Field(default="", max_length=MAX_EXPLANATION_CHARS)
    is_code: bool = False


class SkipRequest(BaseModel):
    turn_id: str


MAX_FEEDBACK_CHARS = 1000


class AppFeedbackRequest(BaseModel):
    kind: Literal["bug", "idea"]
    message: str = Field(min_length=1, max_length=MAX_FEEDBACK_CHARS)
    app_version: str | None = Field(default=None, max_length=32)


class FeedbackRequest(BaseModel):
    helpful: bool
    comment: str | None = Field(default=None, max_length=MAX_FEEDBACK_CHARS)


class MetaResponse(BaseModel):
    version: str
    model: str
    configured: bool


class TopicOut(BaseModel):
    id: str
    label: str
    covers: str


class DifficultyOut(BaseModel):
    id: str
    label: str
    seniority: str
    topics: list[TopicOut]


class CatalogResponse(BaseModel):
    difficulties: list[DifficultyOut]


class PendingQuestionOut(BaseModel):
    """The question as the candidate may see it, without its answer key."""

    question_id: str
    text: str
    index: int
    total: int
    kind: str
    reason: str | None
    topic: str
    coding: dict[str, Any] | None = None


class SessionStateResponse(BaseModel):
    session_id: str
    topic: str
    question_total: int
    asked_count: int
    questions_remaining: int
    pending: PendingQuestionOut | None
    history: list[dict[str, Any]]
    finished: bool


class ScorecardResponse(BaseModel):
    session_id: str
    topic: str
    difficulty: str
    overall: int
    dimensions: dict[str, int]
    missing: list[str]
    turns: list[dict[str, Any]]


class TopicProgressOut(BaseModel):
    id: str
    name: str
    covers: str
    difficulty: str
    status: str
    score: int | None = None


class InterviewSummaryOut(BaseModel):
    session_id: str
    title: str
    date: str | None = None
    questions: int
    score: int | None = None


class RecommendationOut(BaseModel):
    topic_id: str
    topic_name: str
    reason: str
    difficulty: str
    question_count: int
    minutes: int


class ProgressSummaryOut(BaseModel):
    first_score: int
    latest_score: int
    strongest: str
    most_improved: str
    practise_next: str


class RoundStatsOut(BaseModel):
    scored: int
    skipped: int
    change: int | None = None


class SummaryResponse(BaseModel):
    first_name: str = ""
    plan: str
    free_total: int
    free_remaining: int
    bonus_credits: int = 0
    completed_interviews: int
    unfinished_sessions: int = 0
    interview_count: int = 0
    theory_score: int | None = None
    coding_score: int | None = None
    theory: RoundStatsOut | None = None
    coding: RoundStatsOut | None = None
    coding_skills: dict[str, float] = Field(default_factory=dict)
    readiness: int | None = None
    readiness_band: str | None = None
    topics: list[TopicProgressOut] = Field(default_factory=list)
    recent: list[InterviewSummaryOut] = Field(default_factory=list)
    next: RecommendationOut | None = None
    progress: ProgressSummaryOut | None = None
    pro_price: str | None = None
    next_free_interview_at: str | None = None
    referral_available: bool = False
    first_interview_free: bool = False
    coding_levels: list[str] = Field(default_factory=list)


ReadinessLevel = Literal["junior", "mid", "senior"]


class OverallOut(BaseModel):
    score: int | None
    band: Band | None


class SideScoreOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    score: int | None
    band: Band | None
    count: int
    last_score: int | None
    last_at: datetime | None


class WeightsOut(BaseModel):
    theory: float
    coding: float


class BandsOut(BaseModel):
    """The lowest score in each band above "needs work"."""

    developing: int
    interview_ready: int


class NextStepOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    kind: StepKind
    topic_id: str | None
    topic_name: str | None


class WeakestTopicOut(BaseModel):
    id: str
    name: str
    score: int


class TopicScoreOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    name: str
    last_score: int | None


class RecentSessionOut(BaseModel):
    id: str
    round: Literal["interview", "coding"]
    title: str
    topic_name: str | None
    level: ReadinessLevel
    score: int
    question_count: int
    completed_at: datetime


class ReadinessResponse(BaseModel):
    level: ReadinessLevel
    state: State
    overall: OverallOut
    theory: SideScoreOut
    coding: SideScoreOut
    total_sessions: int
    sessions_to_final: int
    weights: WeightsOut
    window: int
    final_min_sessions: int
    bands: BandsOut
    next_step: NextStepOut
    weakest_topic: WeakestTopicOut | None
    topics: list[TopicScoreOut]
    recent_sessions: list[RecentSessionOut]
    coding_offered: bool


class ShareResponse(BaseModel):
    share_id: str
    url: str
    image_url: str
    caption: str
    share_text: str


class ReferralClaimRequest(BaseModel):
    ref: str = Field(min_length=1, max_length=64)


class ReferralClaimResponse(BaseModel):
    status: str
