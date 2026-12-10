"""Runs the real schema and queries against a throwaway Postgres database.

Skipped on a laptop unless TEST_DATABASE_URL is set; always runs on GitHub.
"""

import os
import uuid
from collections.abc import AsyncIterator
from typing import Any
from urllib.parse import urlsplit

import psycopg
import pytest

from app.api.v1.routes import _count_submission
from app.config import Settings
from app.graph import nodes
from app.graph.state import initial_state
from app.providers.base import DIMENSIONS
from app.schemas.wire import SummaryResponse
from app.session.emitter import SessionEmitter
from app.session.registry import SessionHandle
from app.share import content, image
from app.store import pool, progress, results, shares, summary
from app.store.checkpointer import open_checkpointer

SERVER_URL = os.environ.get("TEST_DATABASE_URL", "")

pytestmark = pytest.mark.skipif(
    not SERVER_URL and not os.environ.get("CI"), reason="TEST_DATABASE_URL is not set"
)

# The parts of Supabase that the schema refers to.
SUPABASE_STUB = """
create schema auth;
create table auth.users (id uuid primary key, created_at timestamptz not null default now());
create function auth.uid() returns uuid language sql stable as 'select null::uuid';
"""


async def _start_up(settings: Settings) -> None:
    """Opens the database in the same order as the server does."""
    async with open_checkpointer(settings):
        await pool.open_pool(settings)


async def _query(sql: str, *args: Any) -> list[dict[str, Any]]:
    async with pool.connection() as handle:
        return list(await (await handle.execute(sql, args)).fetchall())


async def _execute(sql: str) -> None:
    async with pool.connection() as handle:
        await handle.execute(sql)


@pytest.fixture
async def settings() -> AsyncIterator[Settings]:
    parts = urlsplit(SERVER_URL)
    assert parts.hostname in ("localhost", "127.0.0.1"), "tests only run on a local database"

    name = f"mettle_test_{uuid.uuid4().hex[:8]}"
    url = parts._replace(path=f"/{name}").geturl()
    async with await psycopg.AsyncConnection.connect(SERVER_URL, autocommit=True) as server:
        await server.execute(f"create database {name}")
        try:
            async with await psycopg.AsyncConnection.connect(url, autocommit=True) as fresh:
                await fresh.execute(SUPABASE_STUB)
            yield Settings(database_url=url, pg_pool_max=2)
        finally:
            await pool.close_pool()
            await server.execute(f"drop database {name} with (force)")


@pytest.fixture
async def user_id(settings: Settings) -> str:
    await _start_up(settings)
    user = str(uuid.uuid4())
    await _query("insert into auth.users (id) values (%s) returning id", user)
    return user


def _scorecard(session_id: str) -> dict[str, Any]:
    dimensions = {"correctness": 4, "depth": 3, "clarity": 4, "structure": 3}
    return {
        "session_id": session_id,
        "topic": "fundamentals",
        "difficulty": "easy",
        "overall": 70,
        "dimensions": dimensions,
        "turns": [
            {
                "question_id": "q-0-0",
                "question": "What is a Key?",
                "answer": "It preserves state.",
                "index": 1,
                "kind": "initial",
                "reason": None,
                "score": dimensions,
                "topic": "fundamentals",
            }
        ],
    }


async def _finish_interview(session_id: str, user: str) -> None:
    started = {
        "session_id": session_id,
        "user_id": user,
        "topic": "fundamentals",
        "difficulty": "easy",
        "mode": "topic",
    }
    await progress.record_start(**started, round="interview")
    assert await progress.record_answer(**started, round="interview")
    assert not await progress.record_answer(**started, round="interview")
    await results.save(_scorecard(session_id), user_id=user, question_total=3)


async def test_the_server_can_start_again_on_the_same_database(settings: Settings) -> None:
    await _start_up(settings)
    await pool.close_pool()
    await _start_up(settings)


async def test_existing_sessions_become_interviews(settings: Settings, user_id: str) -> None:
    await _finish_interview("sesn_old", user_id)
    await _execute("alter table public.sessions drop column round")
    before = await _query("select * from public.sessions")
    await pool.close_pool()

    await _start_up(settings)

    after = await _query("select * from public.sessions")
    assert after == [{**before[0], "round": "interview"}]


async def test_an_interview_is_saved_and_summarised(user_id: str) -> None:
    await _finish_interview("sesn_1", user_id)

    session = (await _query("select * from public.sessions"))[0]
    assert session["round"] == "interview"
    assert session["overall"] == 70
    built = await summary.build(user_id)
    assert built["completed_interviews"] == 1
    assert built["readiness"] == 70
    assert built["recent"][0]["session_id"] == "sesn_1"


async def test_a_coding_round_keeps_its_round(user_id: str) -> None:
    await progress.record_start(
        session_id="sesn_started",
        user_id=user_id,
        topic=None,
        difficulty="easy",
        mode="topic",
        round="coding",
    )
    # A session whose start was never recorded is first saved when it finishes.
    state = initial_state(
        session_id="sesn_finished",
        user_id=user_id,
        topic="fundamentals",
        difficulty="easy",
        question_total=3,
        round="coding",
    )
    await nodes._persist(_scorecard("sesn_finished"), state)

    rows = await _query("select id, round from public.sessions order by id")
    assert rows == [
        {"id": "sesn_finished", "round": "coding"},
        {"id": "sesn_started", "round": "coding"},
    ]


async def test_a_database_set_up_by_hand_can_save_every_round(settings: Settings) -> None:
    """The live database has older rules than the ones a new one gets."""
    user = str(uuid.uuid4())
    async with await psycopg.AsyncConnection.connect(
        settings.postgres_dsn, autocommit=True
    ) as old:
        await old.execute(
            """
            create table public.sessions (
              id text primary key,
              user_id uuid not null references auth.users on delete cascade,
              topic text,
              completed_at timestamptz default now(),
              mode text not null default 'topic',
              constraint sessions_mode_check check (mode in ('quick_check', 'topic'))
            )
            """
        )
        await old.execute(
            """
            create table public.turns (
              session_id text not null references public.sessions on delete cascade,
              position int not null,
              question_id text not null,
              question text not null,
              total int not null,
              kind text not null,
              reason text,
              answer text,
              correctness int,
              depth int,
              clarity int,
              structure int,
              missing jsonb not null default '[]',
              primary key (session_id, position)
            )
            """
        )
        await old.execute("insert into auth.users (id) values (%s)", (user,))

    await _start_up(settings)
    await pool.close_pool()
    await _start_up(settings)

    for round in ("interview", "coding"):
        handle = SessionHandle(
            session_id=f"sesn_{round}",
            user_id=user,
            topic="fundamentals",
            difficulty="easy",
            question_total=3,
            emitter=SessionEmitter(),
            round=round,
        )
        await _count_submission(handle, user)

    card = _scorecard("sesn_interview")
    card["turns"].append({**card["turns"][0], "question_id": "q-0-f", "kind": "follow_up"})
    await results.save(card, user_id=user, question_total=3)

    saved = await _query("select kind from public.turns order by ordinal")
    assert [row["kind"] for row in saved][-1] == "follow_up"
    assert len(await _query("select id from public.sessions where answered_count = 1")) == 2


async def test_an_unknown_round_is_refused(user_id: str) -> None:
    await _finish_interview("sesn_1", user_id)

    with pytest.raises(psycopg.errors.CheckViolation):
        await _execute("update public.sessions set round = 'quiz'")


async def test_every_table_has_row_level_security(user_id: str) -> None:
    tables = await _query(
        "select relname, relrowsecurity from pg_class "
        "where relnamespace = 'public'::regnamespace and relkind = 'r'"
    )

    assert {"sessions", "checkpoints"} <= {row["relname"] for row in tables}
    assert [row["relname"] for row in tables if not row["relrowsecurity"]] == []


CODING_SCORES = {"correctness": 5, "edge_cases": 4, "readability": 4, "flutter_idioms": 3}


async def _finish_coding_round(session_id: str, user: str, topic: str = "fundamentals") -> None:
    started = {
        "session_id": session_id,
        "user_id": user,
        "topic": topic,
        "difficulty": "easy",
        "mode": "quick_check",
    }
    await progress.record_start(**started, round="coding")
    await progress.record_answer(**started, round="coding")
    card = _scorecard(session_id)
    card["overall"] = 10
    card["dimensions"] = CODING_SCORES
    card["turns"][0]["score"] = CODING_SCORES
    await results.save(card, user_id=user, question_total=3, round="coding")


async def test_coding_scores_are_saved_as_a_map(user_id: str) -> None:
    await _finish_coding_round("sesn_code", user_id)

    for table in ("sessions", "turns"):
        row = (await _query(f"select * from public.{table}"))[0]
        assert row["scores"] == CODING_SCORES
        assert [row[name] for name in DIMENSIONS] == [None] * 4


async def test_interview_scores_stay_in_their_own_columns(user_id: str) -> None:
    await _finish_interview("sesn_1", user_id)

    for table in ("sessions", "turns"):
        row = (await _query(f"select * from public.{table}"))[0]
        assert row["scores"] is None
        assert [row[name] for name in DIMENSIONS] == [4, 3, 4, 3]


async def test_a_coding_round_only_moves_the_coding_and_overall_scores(user_id: str) -> None:
    await _finish_interview("sesn_1", user_id)
    await _finish_interview("sesn_2", user_id)
    before = await summary.build(user_id)

    await _finish_coding_round("sesn_code", user_id)
    after = await summary.build(user_id)

    changed = {key for key in after if after[key] != before[key]}
    assert changed == {
        "completed_interviews",
        "recent",
        "coding_score",
        "coding",
        "coding_skills",
        "readiness",
        "readiness_band",
    }
    assert (after["theory_score"], after["coding_score"]) == (70, 10)
    assert after["readiness"] == 40
    assert after["completed_interviews"] == 3
    assert after["interview_count"] == 2
    assert after["recent"][0]["title"] == "Coding round · Junior"
    assert after["recent"][0]["score"] == 10


async def test_the_dashboard_works_with_only_coding_rounds(user_id: str) -> None:
    await _finish_coding_round("sesn_code", user_id)

    built = await summary.build(user_id)

    SummaryResponse.model_validate(built)
    assert built["completed_interviews"] == 1
    assert (built["theory_score"], built["coding_score"]) == (None, 10)
    assert built["readiness"] == 10
    assert built["progress"] is None
    assert {topic["status"] for topic in built["topics"]} == {"notTried"}


async def test_coding_questions_already_asked_are_remembered(user_id: str) -> None:
    await _finish_interview("sesn_1", user_id)
    assert await results.seen_coding_questions(user_id) == set()

    card = _scorecard("sesn_code")
    card["dimensions"] = CODING_SCORES
    card["turns"][0]["score"] = CODING_SCORES
    card["turns"][0]["details"] = {"question": {"id": "easy-write-01"}, "summary": "Good."}
    await results.save(card, user_id=user_id, question_total=3, round="coding")

    assert await results.seen_coding_questions(user_id) == {"easy-write-01"}
    assert await results.seen_coding_questions(str(uuid.uuid4())) == set()
    saved = await _query("select details from public.turns where session_id = 'sesn_code'")
    assert saved[0]["details"]["summary"] == "Good."


async def test_a_shared_coding_round_shows_its_own_scores(user_id: str) -> None:
    await _finish_coding_round("sesn_code", user_id)
    await _finish_interview("sesn_1", user_id)

    coding = (await shares.share_session(user_id, "sesn_code")).card
    interview = (await shares.share_session(user_id, "sesn_1")).card

    assert coding and interview
    assert content.dimensions_line(coding) == (
        "Correctness 5/5 · Edge cases 4/5 · Readability 4/5 · Flutter idioms 3/5"
    )
    assert "coding round" in content.description(coding)
    assert content.dimensions_line(interview) == (
        "Correctness 4/5 · Depth 3/5 · Clarity 4/5 · Structure 3/5"
    )
    assert "mock interview" in content.share_text(interview)
    assert image.render_card(coding) != image.render_card(interview)
