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

import httpx  # noqa: E402
import pytest  # noqa: E402
from langgraph.checkpoint.memory import MemorySaver  # noqa: E402

from app.api.v1 import routes  # noqa: E402
from app.data.catalog import BankQuestion  # noqa: E402
from app.graph import nodes  # noqa: E402
from app.graph.build import build_graph  # noqa: E402
from app.main import create_app  # noqa: E402
from app.providers.base import GradeRequest, QuestionRequest, TurnScore  # noqa: E402
from app.session import registry  # noqa: E402

KEY_POINTS = ["SECRET-POINT-ONE", "SECRET-POINT-TWO"]
STRONG_ANSWER = "SECRET-STRONG-ANSWER"


class FakeProvider:
    """Stands in for the model. Tests set `score` to steer the interview."""

    def __init__(self) -> None:
        self.score = 5

    async def stream_question(self, req: QuestionRequest) -> AsyncIterator[str]:
        yield "Can you say more?"

    async def grade(self, req: GradeRequest) -> TurnScore:
        return TurnScore(
            correctness=self.score, depth=self.score, clarity=self.score, structure=self.score
        )


@pytest.fixture
def provider(monkeypatch: pytest.MonkeyPatch) -> FakeProvider:
    fake = FakeProvider()
    question = BankQuestion(
        text="What is a Key?", key_points=KEY_POINTS, strong_answer=STRONG_ANSWER
    )
    monkeypatch.setattr(routes, "get_provider", lambda: fake)
    monkeypatch.setattr(nodes, "get_provider", lambda: fake)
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
