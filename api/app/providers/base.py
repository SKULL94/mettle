from collections.abc import AsyncIterator
from typing import Literal, Protocol

from pydantic import BaseModel, Field

DIMENSIONS = ("correctness", "depth", "clarity", "structure")
CODING_DIMENSIONS = ("correctness", "edge_cases", "readability", "flutter_idioms")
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


class TurnScore(BaseModel):
    correctness: int = Field(ge=0, le=5)
    depth: int = Field(ge=0, le=5)
    clarity: int = Field(ge=0, le=5)
    structure: int = Field(ge=0, le=5)
    missing: list[str] = Field(default_factory=list)
    notes: str = ""
    key_points: list[KeyPointResult] = Field(default_factory=list)
    factual_errors: list[str] = Field(default_factory=list)
    strong_answer: str = ""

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
        return all(getattr(self, name) <= 1 for name in DIMENSIONS)


class LLMProvider(Protocol):
    def stream_question(self, req: QuestionRequest) -> AsyncIterator[str]: ...

    async def grade(self, req: GradeRequest) -> TurnScore: ...
