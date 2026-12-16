from typing import Any

from ..config import get_settings
from ..data.catalog import catalog
from ..readiness import Rules, SessionScore, TopicRef, compute
from . import pool
from .summary import topic_name

LEVELS = {"junior": "easy", "mid": "medium", "senior": "hard"}
LEVEL_NAMES = {difficulty: level for level, difficulty in LEVELS.items()}

RECENT_LIMIT = 3


def rules() -> Rules:
    settings = get_settings()
    return Rules(
        theory_weight=settings.readiness_theory_weight,
        coding_weight=settings.readiness_coding_weight,
        window=settings.readiness_window,
        final_min_sessions=settings.readiness_final_min_sessions,
        developing_min=settings.readiness_developing_min,
        ready_min=settings.readiness_ready_min,
    )


async def build(user_id: str, level: str, coding_levels: list[str]) -> dict[str, Any]:
    sessions = await _completed(user_id)
    difficulty = LEVELS[level]
    at_level = [row for row in sessions if row["difficulty"] == difficulty]
    applied = rules()
    found = compute(
        theory=[_score(row) for row in at_level if row["round"] == "interview"],
        coding=[_score(row) for row in at_level if row["round"] == "coding"],
        topics=[
            TopicRef(topic.id, topic.label)
            for group in catalog()
            if group.id == difficulty
            for topic in group.topics
        ],
        rules=applied,
        coding_offered=difficulty in coding_levels,
    )
    weakest = found.weakest_topic

    return {
        "level": level,
        "state": found.state,
        "overall": {"score": found.score, "band": found.band},
        "theory": found.theory,
        "coding": found.coding,
        "total_sessions": found.total_sessions,
        "sessions_to_final": found.sessions_to_final,
        "weights": {"theory": applied.theory_weight, "coding": applied.coding_weight},
        "window": applied.window,
        "final_min_sessions": applied.final_min_sessions,
        "bands": {"developing": applied.developing_min, "interview_ready": applied.ready_min},
        "next_step": found.next_step,
        "weakest_topic": {"id": weakest.id, "name": weakest.name, "score": weakest.last_score}
        if weakest
        else None,
        "topics": found.topics,
        "recent_sessions": [_recent(row) for row in sessions[:RECENT_LIMIT]],
        "coding_offered": difficulty in coding_levels,
    }


async def _completed(user_id: str) -> list[dict[str, Any]]:
    """Finished sessions, newest first, leaving out any where every question was skipped."""
    if not pool.enabled():
        return []

    async with pool.connection() as handle:
        found = await handle.execute(
            """
            select id, mode, round, topic, difficulty, overall, answered_count, completed_at
              from public.sessions s
             where user_id = %s
               and overall is not null
               and completed_at is not null
               and answered_count > 0
               and (
                 not exists (select 1 from public.turns t where t.session_id = s.id)
                 or exists (
                   select 1 from public.turns t
                    where t.session_id = s.id and btrim(t.answer) <> ''
                 )
               )
             order by completed_at desc
            """,
            (user_id,),
        )
        return list(await found.fetchall())


def _score(row: dict[str, Any]) -> SessionScore:
    return SessionScore(
        score=int(row["overall"]),
        completed_at=row["completed_at"],
        topic_id=row["topic"],
    )


def _recent(row: dict[str, Any]) -> dict[str, Any]:
    is_coding = row["round"] == "coding"
    name = None if is_coding else topic_name(str(row["mode"]), row["topic"])
    return {
        "id": row["id"],
        "round": row["round"],
        "title": name or "Coding & debug",
        "topic_name": name,
        "level": LEVEL_NAMES.get(str(row["difficulty"]), "mid"),
        "score": int(row["overall"]),
        "question_count": int(row["answered_count"]),
        "completed_at": row["completed_at"],
    }
