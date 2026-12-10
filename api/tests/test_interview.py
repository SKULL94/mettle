import asyncio
from collections.abc import Callable
from typing import Any

import httpx

from app.auth.deps import LOCAL_USER
from app.session import registry

from .conftest import KEY_POINTS, STRONG_ANSWER, FakeProvider

TOPIC = "fundamentals"


async def _wait_for(
    client: httpx.AsyncClient, session_id: str, ready: Callable[[dict[str, Any]], bool]
) -> httpx.Response:
    async with asyncio.timeout(5):
        while True:
            response = await client.get(f"/v1/sessions/{session_id}")
            response.raise_for_status()
            if ready(response.json()):
                return response
            await asyncio.sleep(0.01)


async def _start(client: httpx.AsyncClient) -> tuple[str, httpx.Response]:
    created = await client.post("/v1/sessions", json={"topic": TOPIC})
    assert created.status_code == 201
    session_id = created.json()["session_id"]

    handle = await registry.get(session_id, LOCAL_USER)
    await handle.attach()
    return session_id, await _wait_for(client, session_id, lambda body: body["pending"])


async def _answer(client: httpx.AsyncClient, session_id: str, pending: dict[str, Any]) -> None:
    response = await client.post(
        f"/v1/sessions/{session_id}/answer",
        json={"turn_id": pending["question_id"], "answer": "It preserves state."},
    )
    assert response.status_code == 202


async def test_session_hides_the_answer_key_until_answered(client: httpx.AsyncClient) -> None:
    session_id, before = await _start(client)

    for secret in (*KEY_POINTS, STRONG_ANSWER):
        assert secret not in before.text
    shown = {key for key, value in before.json()["pending"].items() if value is not None}
    assert shown == {
        "question_id",
        "text",
        "index",
        "total",
        "kind",
        "topic",
    }

    await _answer(client, session_id, before.json()["pending"])
    after = await _wait_for(client, session_id, lambda body: body["history"])

    assert after.json()["history"][0]["score"]["strong_answer"] == STRONG_ANSWER


async def test_stream_hides_the_answer_key_until_answered(client: httpx.AsyncClient) -> None:
    session_id, _ = await _start(client)
    handle = await registry.get(session_id, LOCAL_USER)
    await handle.emitter.close()

    events = [item async for item in handle.emitter.stream()]

    assert any(name == "question.done" for name, _ in events)
    for secret in (*KEY_POINTS, STRONG_ANSWER):
        assert secret not in str(events)


async def test_interview_runs_to_a_scorecard(client: httpx.AsyncClient) -> None:
    session_id, state = await _start(client)

    for answered in range(1, 4):
        await _answer(client, session_id, state.json()["pending"])
        state = await _wait_for(
            client,
            session_id,
            lambda body, count=answered: (
                len(body["history"]) == count and (body["pending"] or body["finished"])
            ),
        )

    scorecard = (await client.get(f"/v1/sessions/{session_id}/scorecard")).json()
    assert [turn["kind"] for turn in scorecard["turns"]] == ["initial"] * 3
    assert scorecard["dimensions"] == {
        "correctness": 5,
        "depth": 5,
        "clarity": 5,
        "structure": 5,
    }
    assert scorecard["overall"] == 100


async def test_weak_answer_gets_at_most_two_follow_ups(
    client: httpx.AsyncClient, provider: FakeProvider
) -> None:
    provider.score = 2
    session_id, state = await _start(client)
    asked = []

    for answered in range(1, 4):
        asked.append(state.json()["pending"])
        await _answer(client, session_id, asked[-1])
        state = await _wait_for(
            client,
            session_id,
            lambda body, count=answered: len(body["history"]) == count and body["pending"],
        )

    assert [item["kind"] for item in asked] == ["initial", "follow_up", "follow_up"]
    assert state.json()["pending"]["kind"] == "initial"
    assert state.json()["pending"]["index"] == 2


async def test_unknown_session_is_not_found(client: httpx.AsyncClient) -> None:
    response = await client.get("/v1/sessions/sesn_missing")

    assert response.status_code == 404
