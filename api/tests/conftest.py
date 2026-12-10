import os

# Set before the app is imported, so a developer's .env can never point the
# tests at the real database or the paid model.
os.environ.update(
    ANTHROPIC_API_KEY="test-key",
    DATABASE_URL="sqlite+aiosqlite:///:memory:",
    SUPABASE_URL="",
    SUPABASE_SECRET_KEY="",
)

from collections.abc import AsyncIterator  # noqa: E402
from typing import Any  # noqa: E402

import httpx  # noqa: E402
import pytest  # noqa: E402
from langgraph.checkpoint.memory import MemorySaver  # noqa: E402

from app.api.v1 import routes  # noqa: E402
from app.data.catalog import BankQuestion
from app.data.coding import CodingQuestion  # noqa: E402
from app.graph import coding, nodes  # noqa: E402
from app.graph.build import build_graph  # noqa: E402
from app.main import create_app  # noqa: E402
from app.providers.base import (  # noqa: E402
    CodeComment,
    CodeFollowUpRequest,
    CodeFollowUpScore,
    CodeGradeRequest,
    CodeScore,
    GradeRequest,
    KeyPointResult,
    QuestionRequest,
    TurnScore,
)
from app.session import registry  # noqa: E402

KEY_POINTS = ["SECRET-POINT-ONE", "SECRET-POINT-TWO"]
STRONG_ANSWER = "SECRET-STRONG-ANSWER"
FOLLOW_UP_IDEA = "SECRET-IDEA"


def coding_question(number: int, **changes: Any) -> CodingQuestion:
    fields = {
        "id": f"easy-{number}",
        "level": "easy",
        "type": "write_code",
        "topic": "State",
        "title": f"Task {number}",
        "description": "Make it work.",
        "file_name": "a.dart",
        "already_in_project": ["Api.load()"],
        "starter_code": "void main() {}",
        "must_cover": KEY_POINTS,
        "strong_answer": STRONG_ANSWER,
        "follow_up_ideas": [FOLLOW_UP_IDEA],
        "reviewed": True,
    }
    return CodingQuestion.model_validate({**fields, **changes})


class FakeProvider:
    """Stands in for the model. Tests set `score` to steer the interview."""

    def __init__(self) -> None:
        self.score = 5
        self.code_verdicts = ["covered", "covered"]
        self.follow_up_verdicts: list[str] = []
        self.lines = (1, 1)
        self.comments: list[CodeComment] = []
        self.asked: list[Any] = []

    async def stream_question(self, req: QuestionRequest) -> AsyncIterator[str]:
        yield "Can you say more?"

    async def grade(self, req: GradeRequest) -> TurnScore:
        return TurnScore(
            correctness=self.score, depth=self.score, clarity=self.score, structure=self.score
        )

    async def stream_code_follow_up(self, req: CodeFollowUpRequest) -> AsyncIterator[str]:
        self.asked.append(req)
        yield "Why this line?"

    async def grade_code(self, req: CodeGradeRequest) -> CodeScore:
        self.asked.append(req)
        return CodeScore(
            correctness=1,
            edge_cases=3,
            readability=4,
            flutter_idioms=4,
            notes="A good start.",
            key_points=_verdicts(self.code_verdicts),
            comments=self.comments,
            follow_up_lines=self.lines,
        )

    async def grade_code_follow_up(self, req: CodeFollowUpRequest) -> CodeFollowUpScore:
        self.asked.append(req)
        return CodeFollowUpScore(
            key_points=_verdicts(self.follow_up_verdicts), summary="That helps."
        )


def _verdicts(statuses: list[str]) -> list[KeyPointResult]:
    return [
        KeyPointResult.model_validate({"index": index, "status": status, "evidence": "seen"})
        for index, status in enumerate(statuses)
    ]


@pytest.fixture
def provider(monkeypatch: pytest.MonkeyPatch) -> FakeProvider:
    fake = FakeProvider()
    question = BankQuestion(
        text="What is a Key?", key_points=KEY_POINTS, strong_answer=STRONG_ANSWER
    )
    monkeypatch.setattr(routes, "get_provider", lambda: fake)
    monkeypatch.setattr(nodes, "get_provider", lambda: fake)
    monkeypatch.setattr(coding, "get_provider", lambda: fake)
    monkeypatch.setattr(nodes, "planned_question", lambda *args: question)
    monkeypatch.setattr(nodes, "SCRIPTED_WORD_DELAY", 0)
    return fake


@pytest.fixture
async def client(provider: FakeProvider) -> AsyncIterator[httpx.AsyncClient]:
    registry.set_graph(build_graph(MemorySaver()))
    transport = httpx.ASGITransport(app=create_app())
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as http:
        yield http
    await registry.close_all()
