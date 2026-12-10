import asyncio
from typing import Any

import httpx
import pytest

from app.auth.deps import LOCAL_USER
from app.data import coding as catalog
from app.providers.base import CodeComment
from app.session import registry

from .conftest import FOLLOW_UP_IDEA, KEY_POINTS, STRONG_ANSWER, FakeProvider, coding_question

SECRETS = (*KEY_POINTS, STRONG_ANSWER, FOLLOW_UP_IDEA)
CODE = "void main() {\n  run();\n}"


class Round:
    """Plays a coding round over the API."""

    def __init__(self, client: httpx.AsyncClient, session_id: str) -> None:
        self.client = client
        self.session_id = session_id
        self.turns = 0

    async def state(self) -> dict[str, Any]:
        async with asyncio.timeout(5):
            while True:
                found = (await self.client.get(f"/v1/sessions/{self.session_id}")).json()
                ready = found["pending"] or found["finished"]
                if ready and len(found["history"]) == self.turns:
                    return found
                await asyncio.sleep(0.01)

    async def answer(self, code: str = CODE, **extra: Any) -> dict[str, Any]:
        pending = (await self.state())["pending"]
        response = await self.client.post(
            f"/v1/sessions/{self.session_id}/answer",
            json={"turn_id": pending["question_id"], "answer": code, "is_code": True, **extra},
        )
        assert response.status_code == 202
        self.turns += 1
        return await self.state()

    async def skip(self) -> dict[str, Any]:
        pending = (await self.state())["pending"]
        await self.client.post(
            f"/v1/sessions/{self.session_id}/skip", json={"turn_id": pending["question_id"]}
        )
        self.turns += 1
        return await self.state()

    async def scorecard(self) -> dict[str, Any]:
        return (await self.client.get(f"/v1/sessions/{self.session_id}/scorecard")).json()


@pytest.fixture
def bank(monkeypatch: pytest.MonkeyPatch) -> list[catalog.CodingQuestion]:
    found = [
        coding_question(1),
        coding_question(2),
        coding_question(3, type="find_bug", error_message="It crashes"),
    ]
    monkeypatch.setattr(catalog, "_from_disk", lambda: found)
    return found


@pytest.fixture
async def coding_round(client: httpx.AsyncClient, bank: list[catalog.CodingQuestion]) -> Round:
    created = await client.post("/v1/sessions", json={"round": "coding", "difficulty": "easy"})
    assert created.status_code == 201, created.text
    session_id = created.json()["session_id"]
    await (await registry.get(session_id, LOCAL_USER)).attach()
    return Round(client, session_id)


async def test_a_round_is_two_tasks_and_a_bug(coding_round: Round) -> None:
    kinds = []
    for _ in range(3):
        kinds.append((await coding_round.state())["pending"]["coding"]["type"])
        await coding_round.answer(explanation="It leaked.")

    assert kinds == ["write_code", "write_code", "find_bug"]
    assert (await coding_round.state())["finished"]


async def test_nothing_secret_is_sent_before_the_round_ends(
    coding_round: Round, provider: FakeProvider
) -> None:
    provider.code_verdicts = ["covered", "missed"]
    provider.follow_up_verdicts = ["covered"]
    question = await coding_round.state()
    assert not any(secret in str(question["pending"]) for secret in SECRETS)

    follow_up = await coding_round.answer()
    assert follow_up["pending"]["kind"] == "follow_up"
    assert not any(secret in str(follow_up["pending"]) for secret in SECRETS)

    handle = await registry.get(coding_round.session_id, LOCAL_USER)
    await handle.emitter.close()
    events = [event async for event in handle.emitter.stream()]
    assert any(name == "grade.done" for name, _ in events)
    assert not any(secret in str(events) for secret in SECRETS)


async def test_correctness_comes_from_the_answer_key(coding_round: Round) -> None:
    for _ in range(3):
        await coding_round.answer(explanation="It leaked.")

    card = await coding_round.scorecard()
    assert card["dimensions"] == {
        "correctness": 5,
        "edge_cases": 3,
        "readability": 4,
        "flutter_idioms": 4,
    }
    assert card["overall"] == 80
    assert card["turns"][0]["details"]["summary"] == "A good start."


async def test_a_follow_up_earns_back_a_missed_point(
    coding_round: Round, provider: FakeProvider
) -> None:
    provider.code_verdicts = ["covered", "missed"]
    provider.follow_up_verdicts = ["covered"]

    state = await coding_round.answer()
    assert state["pending"]["reason"] == "correctness"
    assert state["pending"]["coding"]["submitted_code"] == CODE
    assert state["pending"]["coding"]["highlight"] == [1, 1]
    before = state["history"][0]["score"]["correctness"]

    state = await coding_round.answer("Because it is async.", is_code=False)

    first = state["history"][0]["score"]
    assert before == 3
    assert first["correctness"] == 5
    assert [point.get("from_follow_up", False) for point in first["key_points"]] == [False, True]
    assert first["missing"] == []
    assert state["pending"]["kind"] == "initial"


async def test_a_follow_up_is_not_averaged_into_the_score(
    coding_round: Round, provider: FakeProvider
) -> None:
    provider.code_verdicts = ["covered", "missed"]
    provider.follow_up_verdicts = ["covered"]
    while not (await coding_round.state())["finished"]:
        await coding_round.answer(explanation="It leaked.")

    card = await coding_round.scorecard()

    assert [turn["kind"] for turn in card["turns"]] == ["initial", "follow_up"] * 3
    assert card["dimensions"]["correctness"] == 5
    assert card["overall"] == 80


async def test_there_are_at_most_two_follow_ups(
    coding_round: Round, provider: FakeProvider
) -> None:
    provider.code_verdicts = ["missed", "missed"]
    provider.follow_up_verdicts = ["missed", "missed"]

    kinds = [(await coding_round.answer())["pending"]["kind"] for _ in range(3)]

    assert kinds == ["follow_up", "follow_up", "initial"]
    follow_ups = [item for item in provider.asked if hasattr(item, "earlier")]
    assert any(item.earlier for item in follow_ups)


async def test_a_skipped_follow_up_moves_on(coding_round: Round, provider: FakeProvider) -> None:
    provider.code_verdicts = ["missed", "missed"]
    await coding_round.answer()

    state = await coding_round.skip()

    assert state["pending"]["kind"] == "initial"
    assert state["pending"]["index"] == 2


async def test_a_skipped_task_scores_nothing_and_is_not_probed(coding_round: Round) -> None:
    state = await coding_round.skip()

    score = state["history"][0]["score"]
    assert score["correctness"] == 0
    assert score["strong_answer"] == STRONG_ANSWER
    assert {point["status"] for point in score["key_points"]} == {"missed"}
    assert state["pending"]["kind"] == "initial"


@pytest.mark.parametrize(("explanation", "correctness"), [("It leaked.", 5), ("  ", 4)])
async def test_a_fix_without_an_explanation_scores_lower(
    coding_round: Round, explanation: str, correctness: int
) -> None:
    await coding_round.answer()
    await coding_round.answer()
    state = await coding_round.answer(explanation=explanation)

    assert state["history"][2]["score"]["correctness"] == correctness
    assert state["history"][2]["details"]["explanation"] == explanation


@pytest.mark.parametrize("lines", [(0, 0), (2, 9), (3, 1), (-1, 2)])
async def test_lines_that_do_not_exist_are_not_highlighted(
    coding_round: Round, provider: FakeProvider, lines: tuple[int, int]
) -> None:
    provider.code_verdicts = ["missed", "missed"]
    provider.lines = lines

    state = await coding_round.answer()

    assert state["pending"]["coding"]["highlight"] is None


async def test_a_comment_on_a_missing_line_goes_to_the_top(
    coding_round: Round, provider: FakeProvider
) -> None:
    provider.comments = [
        CodeComment(line=2, kind="good", text="Nice."),
        CodeComment(line=40, kind="missed", text="Where is it?"),
    ]

    state = await coding_round.answer()

    assert [item["line"] for item in state["history"][0]["details"]["comments"]] == [2, 0]


async def test_a_follow_up_survives_a_restart(coding_round: Round, provider: FakeProvider) -> None:
    provider.code_verdicts = ["covered", "missed"]
    provider.follow_up_verdicts = ["covered"]
    await coding_round.answer()
    await registry.close_all()

    handle = await registry.get(coding_round.session_id, LOCAL_USER)
    await handle.attach()
    await coding_round.answer("Because.", is_code=False)
    await handle.emitter.close()
    events = dict([event async for event in handle.emitter.stream()][:2])

    assert events["question.done"]["coding"]["submitted_code"] == CODE
    request = provider.asked[-1]
    assert (request.answer, request.answer_is_code) == ("Because.", False)


async def test_coding_is_unavailable_until_questions_are_reviewed(
    client: httpx.AsyncClient, bank: list[catalog.CodingQuestion]
) -> None:
    bank[0].reviewed = False

    response = await client.post("/v1/sessions", json={"round": "coding", "difficulty": "easy"})

    assert response.status_code == 503
    assert (await client.get("/v1/me/summary")).json()["coding_levels"] == []


async def test_the_dashboard_lists_levels_with_enough_questions(
    client: httpx.AsyncClient, bank: list[catalog.CodingQuestion]
) -> None:
    assert (await client.get("/v1/me/summary")).json()["coding_levels"] == ["easy"]

    response = await client.post("/v1/sessions", json={"round": "coding", "difficulty": "hard"})
    assert response.status_code == 503


async def test_questions_the_user_has_had_come_last(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    found = [coding_question(number) for number in range(4)]
    found += [coding_question(number, type="find_bug") for number in (4, 5)]
    monkeypatch.setattr(catalog, "_from_disk", lambda: found)

    for _ in range(20):
        picked = await catalog.plan_round("easy", {"easy-0", "easy-1", "easy-4"})
        assert {question.id for question in picked} == {"easy-2", "easy-3", "easy-5"}


async def test_a_broken_edit_keeps_the_last_good_questions(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    class Remote:
        can_fetch_coding_seeds = True

    texts = iter(["questions: []", "questions: [", httpx.ConnectError("down")])

    async def download(_: Any) -> str:
        text = next(texts)
        if isinstance(text, Exception):
            raise text
        return text

    good = [coding_question(1)]
    monkeypatch.setattr(catalog, "get_settings", lambda: Remote())
    monkeypatch.setattr(catalog, "_download", download)
    monkeypatch.setattr(catalog, "REFRESH_SECONDS", -1)
    monkeypatch.setattr(catalog, "_downloaded", None)
    monkeypatch.setattr(catalog, "_from_disk", lambda: good)

    assert await catalog.questions() == []
    monkeypatch.setattr(catalog, "_downloaded", good)
    assert await catalog.questions() == good
    assert await catalog.questions() == good


def test_question_ids_must_be_unique() -> None:
    entry = coding_question(1).model_dump()

    with pytest.raises(catalog.ContentError):
        catalog.parse(catalog.yaml.safe_dump({"questions": [entry, entry]}))
