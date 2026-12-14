import asyncio

import httpx
import pytest

from app.auth.deps import LOCAL_USER
from app.graph.state import Round, initial_state
from app.session import registry

from .conftest import coding_question


async def test_new_sessions_are_interviews(client: httpx.AsyncClient) -> None:
    created = await client.post("/v1/sessions", json={"topic": "fundamentals"})
    handle = await registry.get(created.json()["session_id"], LOCAL_USER)

    assert handle.round == "interview"


async def test_a_session_saved_before_rounds_existed_is_an_interview(
    client: httpx.AsyncClient,
) -> None:
    state = initial_state(
        session_id="sesn_old",
        user_id=LOCAL_USER,
        topic="fundamentals",
        difficulty="easy",
        question_total=3,
    )
    del state["round"]
    thread = registry.thread_id(LOCAL_USER, "sesn_old")
    await registry.graph().ainvoke(state, {"configurable": {"thread_id": thread}})

    handle = await registry.get("sesn_old", LOCAL_USER)

    assert handle.round == "interview"


@pytest.mark.parametrize("round", ["interview", "coding"])
async def test_the_round_survives_a_restart(client: httpx.AsyncClient, round: Round) -> None:
    started = await registry.create(
        topic="fundamentals",
        difficulty="easy",
        question_count=3,
        user_id=LOCAL_USER,
        round=round,
        coding_questions=[coding_question(1).for_session()],
    )
    await started.attach()
    async with asyncio.timeout(5):
        while not (await started.snapshot()).get("pending"):
            await asyncio.sleep(0.01)
    await registry.close_all()

    handle = await registry.get(started.session_id, LOCAL_USER)

    assert handle is not started
    assert handle.round == round
