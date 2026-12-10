import logging
from typing import Any

from psycopg.types.json import Json

from ..config import get_settings
from ..graph.state import Round
from ..providers.base import CODING_DIMENSIONS, DIMENSIONS
from . import pool

log = logging.getLogger("mettle.results")


def _score(score: dict[str, Any], key: str) -> int | None:
    value = score.get(key)
    return int(value) if value is not None else None


def _score_columns(score: dict[str, Any], round: Round) -> tuple[int | None, ...]:
    """Interview scores have a column each; a coding round leaves those empty.

    Filling only `correctness`, which both rounds share, would make a coding
    turn look like a broken interview turn.
    """
    if round == "coding":
        return tuple(None for _ in DIMENSIONS)
    return tuple(_score(score, name) for name in DIMENSIONS)


def _score_map(score: dict[str, Any], round: Round) -> Json | None:
    if round != "coding":
        return None
    return Json({name: int(score[name]) for name in CODING_DIMENSIONS if name in score})


async def save(
    scorecard: dict[str, Any],
    user_id: str,
    question_total: int,
    round: Round = "interview",
) -> None:
    if not pool.enabled():
        return

    dimensions = {name: 0 for name in DIMENSIONS} | (scorecard.get("dimensions") or {})
    turns = list(scorecard.get("turns") or [])

    async with pool.connection() as handle, handle.transaction():
        await handle.execute(
            """
            insert into public.sessions
              (id, user_id, topic, difficulty, model, overall,
               correctness, depth, clarity, structure, missing, round, scores)
            values (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            on conflict (id) do update
               set overall      = excluded.overall,
                   correctness  = excluded.correctness,
                   depth        = excluded.depth,
                   clarity      = excluded.clarity,
                   structure    = excluded.structure,
                   missing      = excluded.missing,
                   scores       = excluded.scores,
                   model        = excluded.model,
                   topic        = coalesce(public.sessions.topic, excluded.topic),
                   difficulty   = excluded.difficulty,
                   completed_at = now()
            """,
            (
                scorecard["session_id"],
                user_id,
                scorecard["topic"],
                scorecard["difficulty"],
                get_settings().anthropic_model,
                int(scorecard.get("overall") or 0),
                *_score_columns(dimensions, round),
                Json(scorecard.get("missing") or []),
                round,
                _score_map(dimensions, round),
            ),
        )

        await handle.execute(
            "delete from public.turns where session_id = %s",
            (scorecard["session_id"],),
        )

        for ordinal, turn in enumerate(turns):
            score = turn.get("score") or {}
            await handle.execute(
                """
                insert into public.turns
                  (session_id, ordinal, position, question_id, question, total,
                   kind, reason, answer, correctness, depth, clarity, structure,
                   missing, topic, key_points, strong_answer, scores, details)
                values (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """,
                (
                    scorecard["session_id"],
                    ordinal,
                    int(turn.get("index") or 0),
                    turn.get("question_id") or "",
                    turn.get("question") or "",
                    question_total,
                    turn.get("kind") or "initial",
                    turn.get("reason"),
                    turn.get("answer") or "",
                    *_score_columns(score, round),
                    Json(score.get("missing") or []),
                    turn.get("topic") or scorecard.get("topic"),
                    Json(score["key_points"]) if score.get("key_points") else None,
                    score.get("strong_answer") or None,
                    _score_map(score, round),
                    Json(turn["details"]) if turn.get("details") else None,
                ),
            )

    log.info("persisted session=%s turns=%s", scorecard["session_id"], len(turns))


async def seen_coding_questions(user_id: str) -> set[str]:
    if not pool.enabled():
        return set()

    async with pool.connection() as handle:
        found = await handle.execute(
            """
            select distinct t.details #>> '{question,id}' as id
              from public.turns t
              join public.sessions s on s.id = t.session_id
             where s.user_id = %s and s.round = 'coding'
            """,
            (user_id,),
        )
        return {str(row["id"]) for row in await found.fetchall() if row["id"]}
