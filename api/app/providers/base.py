from collections.abc import AsyncIterator
from typing import Literal, Protocol

from pydantic import BaseModel, Field

DIMENSIONS = ("correctness", "depth", "clarity", "structure")
CODING_DIMENSIONS = ("correctness", "edge_cases", "readability", "flutter_idioms")
# Only these decide a follow-up probe; a messy but right answer doesn't need one.
SUBSTANTIVE_DIMENSIONS = ("correctness", "depth")


class QuestionRequest(BaseModel):
    topic: str
    topic_label: str
    topic_covers: str
    difficulty: str
    seniority: str
    difficulty_brief: str
    index: int
    total: int
    is_follow_up: bool = False
    weak_dimension: str | None = None
    previous_question: str | None = None
    previous_answer: str | None = None
    asked: list[str] = Field(default_factory=list)
    seed_scenario: str | None = None
    seed_probes: str | None = None
    seed_must_cover: list[str] = Field(default_factory=list)
    missed_points: list[str] = Field(default_factory=list)


class GradeRequest(BaseModel):
    topic_label: str
    difficulty: str
    seniority: str
    question: str
    answer: str
    must_cover: list[str] = Field(default_factory=list)


KeyPointStatus = Literal["covered", "partial", "missed"]


class KeyPointResult(BaseModel):
    index: int = -1
    text: str = ""
    status: KeyPointStatus
    evidence: str = ""


class Score(BaseModel):
    correctness: int = Field(ge=0, le=5)
    missing: list[str] = Field(default_factory=list)
    notes: str = ""
    key_points: list[KeyPointResult] = Field(default_factory=list)
    factual_errors: list[str] = Field(default_factory=list)
    strong_answer: str = ""


class TurnScore(Score):
    depth: int = Field(ge=0, le=5)
    clarity: int = Field(ge=0, le=5)
    structure: int = Field(ge=0, le=5)

    @property
    def weakest(self) -> int:
        return min(int(getattr(self, name)) for name in DIMENSIONS)

    @property
    def weakest_dimension(self) -> str:
        lowest = self.weakest
        return next(name for name in DIMENSIONS if getattr(self, name) == lowest)

    @property
    def weakest_substantive(self) -> int:
        return min(int(getattr(self, name)) for name in SUBSTANTIVE_DIMENSIONS)

    @property
    def weakest_substantive_dimension(self) -> str:
        lowest = self.weakest_substantive
        return next(name for name in SUBSTANTIVE_DIMENSIONS if getattr(self, name) == lowest)

    @property
    def is_non_answer(self) -> bool:
        """Nothing worth probing, such as "I don't know"."""
        return all(getattr(self, name) <= 1 for name in DIMENSIONS)


class CodeComment(BaseModel):
    line: int
    kind: Literal["good", "missed", "syntax"]
    text: str


class CodeScore(Score):
    edge_cases: int = Field(ge=0, le=5)
    readability: int = Field(ge=0, le=5)
    flutter_idioms: int = Field(ge=0, le=5)
    comments: list[CodeComment] = Field(default_factory=list)
    # The first and last line to ask about next; (0, 0) when nothing stands out.
    follow_up_lines: tuple[int, int] = (0, 0)

    @property
    def weakest_dimension(self) -> str:
        return min(CODING_DIMENSIONS, key=lambda name: int(getattr(self, name)))

    @property
    def is_non_answer(self) -> bool:
        return all(getattr(self, name) <= 1 for name in CODING_DIMENSIONS)


class CodeGradeRequest(BaseModel):
    type: Literal["write_code", "find_bug"]
    title: str
    description: str
    already_in_project: list[str]
    error_message: str
    starter_code: str
    seniority: str
    code: str
    explanation: str = ""
    must_cover: list[str] = Field(default_factory=list)


class CodeFollowUpRequest(BaseModel):
    seniority: str
    title: str
    description: str
    code: str
    points: list[str]
    lines: list[int] | None = None
    weak_dimension: str = ""
    ideas: list[str] = Field(default_factory=list)
    earlier: list[tuple[str, str]] = Field(default_factory=list)
    question: str = ""
    answer: str = ""
    answer_is_code: bool = False


class CodeFollowUpScore(BaseModel):
    key_points: list[KeyPointResult] = Field(default_factory=list)
    summary: str = ""


class LLMProvider(Protocol):
    """What the graph needs from a model. Questions stream; grades arrive whole."""

    def stream_question(self, req: QuestionRequest) -> AsyncIterator[str]: ...

    async def grade(self, req: GradeRequest) -> TurnScore: ...

    def stream_code_follow_up(self, req: CodeFollowUpRequest) -> AsyncIterator[str]: ...

    async def grade_code(self, req: CodeGradeRequest) -> CodeScore: ...

    async def grade_code_follow_up(self, req: CodeFollowUpRequest) -> CodeFollowUpScore: ...
