from typing import Any

from ..config import get_settings
from ..data.catalog import catalog, resolve
from ..providers.base import CODING_DIMENSIONS
from . import pool, quota

SESSION_MINUTES = {3: 10, 5: 18, 10: 35}

RECENT_LIMIT = 3

# Sessions that count towards a score, so it shows where someone is now.
SCORE_WINDOW = 3

NEEDS_WORK_BELOW = 40
DEVELOPING_BELOW = 70

DIMENSIONS = ("correctness", "depth", "clarity", "structure")


def band(score: int) -> str:
    if score < NEEDS_WORK_BELOW:
        return "needsWork"
    if score < DEVELOPING_BELOW:
        return "developing"
    return "interviewReady"


def topic_status(score: int | None) -> str:
    if score is None:
        return "notTried"
    if score < NEEDS_WORK_BELOW:
        return "needsWork"
    if score < DEVELOPING_BELOW:
        return "developing"
    return "strong"


def session_title(mode: str, topic: str | None, difficulty: str, round: str) -> str:
    if round == "coding":
        return f"Coding round · {level_label(difficulty)}"
    return f"{topic_name(mode, topic)} · {level_label(difficulty)}"


def topic_name(mode: str, topic: str | None) -> str:
    if mode == "quick_check" or topic is None:
        return "Quick check"
    return _label(topic)


def level_label(difficulty: str) -> str:
    return {"easy": "Junior", "medium": "Mid-level", "hard": "Senior"}.get(
        difficulty, "Mid-level"
    )


async def _rows(handle: Any, sql: str, args: tuple[Any, ...]) -> list[dict[str, Any]]:
    found = await handle.execute(sql, args)
    return list(await found.fetchall())


async def build(user_id: str) -> dict[str, Any]:
    allowance = await quota.allowance(user_id) or quota.Allowance(
        base=get_settings().free_sessions_per_user, bonus=0, used=0
    )
    credits = {
        "free_total": allowance.total,
        "free_remaining": allowance.remaining,
        "bonus_credits": allowance.bonus,
    }
    first_interview_free = allowance.welcome

    empty = {
        "plan": "free",
        **credits,
        "completed_interviews": 0,
        "unfinished_sessions": 0,
        "interview_count": 0,
        "theory_score": None,
        "coding_score": None,
        "theory": _round_stats([], 0),
        "coding": _round_stats([], 0),
        "coding_skills": {},
        "readiness": None,
        "readiness_band": None,
        "topics": _all_topics({}),
        "recent": [],
        "next": None,
        "progress": None,
        "first_interview_free": first_interview_free,
    }

    if not pool.enabled():
        return empty

    async with pool.connection() as handle:
        started = await _rows(
            handle,
            """
            select id, mode, round, topic, difficulty, overall, answered_count,
                   completed_at, started_at, scores,
                   exists (select 1 from public.turns t where t.session_id = s.id)
                   and not exists (
                     select 1 from public.turns t
                      where t.session_id = s.id and btrim(t.answer) <> ''
                   ) as all_skipped
              from public.sessions s
             where user_id = %s and answered_count > 0
             order by coalesce(completed_at, started_at) desc
            """,
            (user_id,),
        )

        if not started:
            return empty

        # A session ended early uses a credit but never gets a score or a History entry.
        sessions = [row for row in started if row["overall"] is not None]

        per_topic = await _rows(
            handle,
            """
            select t.topic,
                   avg((t.correctness + t.depth + t.clarity + t.structure) / 20.0 * 100.0) as score,
                   avg(t.depth) as depth,
                   avg(t.correctness) as correctness,
                   avg(t.clarity) as clarity,
                   avg(t.structure) as structure
              from public.turns t
              join public.sessions s on s.id = t.session_id
             where s.user_id = %s
               and s.round = 'interview'
               and t.topic is not null
               and t.correctness is not null
               and not s.id = any(%s)
             group by t.topic
            """,
            (user_id, [row["id"] for row in sessions if row["all_skipped"]]),
        )

    # Topic scores and the trend describe interviews only.
    interviews = [row for row in sessions if row["round"] == "interview"]
    coding_rounds = [row for row in sessions if row["round"] == "coding"]
    scored, skipped = _scored(interviews)
    scored_coding, skipped_coding = _scored(coding_rounds)
    theory = _average(scored[:SCORE_WINDOW])
    coding = _average(scored_coding[:SCORE_WINDOW])
    readiness = overall_readiness(theory, coding)

    topics = {
        str(row["topic"]): {
            "score": round(float(row["score"])),
            "weakest": _weakest_dimension(row),
        }
        for row in per_topic
    }

    return {
        "plan": "free",
        **credits,
        "completed_interviews": len(sessions),
        "unfinished_sessions": len(started) - len(sessions),
        "interview_count": len(interviews),
        "theory_score": theory,
        "coding_score": coding,
        "theory": _round_stats(scored, skipped, _theory_change(scored)),
        "coding": _round_stats(scored_coding, skipped_coding, _coding_change(scored_coding)),
        "coding_skills": _coding_skills(scored_coding),
        "readiness": readiness,
        "readiness_band": band(readiness) if readiness is not None else None,
        "topics": _all_topics(topics),
        "recent": [_recent(row) for row in sessions[:RECENT_LIMIT]],
        "next": _recommendation(topics, sessions),
        "progress": _progress(scored, topics),
    }


def _scored(sessions: list[dict[str, Any]]) -> tuple[list[dict[str, Any]], int]:
    """The sessions that count, newest first, and how many were skipped outright."""
    finished = [row for row in sessions if row["overall"] is not None]
    scored = [row for row in finished if not row["all_skipped"]]
    return scored, len(finished) - len(scored)


def _average(sessions: list[dict[str, Any]]) -> int | None:
    scores = [int(row["overall"]) for row in sessions]
    return round(sum(scores) / len(scores)) if scores else None


def _round_stats(
    scored: list[dict[str, Any]], skipped: int, change: int | None = None
) -> dict[str, Any]:
    return {"scored": len(scored), "skipped": skipped, "change": change}


def _theory_change(scored: list[dict[str, Any]]) -> int | None:
    now = _average(scored[:SCORE_WINDOW])
    before = _average(scored[SCORE_WINDOW : SCORE_WINDOW * 2])
    return now - before if now is not None and before is not None else None


def _coding_change(scored: list[dict[str, Any]]) -> int | None:
    return int(scored[0]["overall"]) - int(scored[1]["overall"]) if len(scored) > 1 else None


def _coding_skills(scored: list[dict[str, Any]]) -> dict[str, float]:
    rounds = [row["scores"] for row in scored if row["scores"]]
    if not rounds:
        return {}
    return {
        name: round(sum(scores.get(name, 0) for scores in rounds) / len(rounds), 1)
        for name in CODING_DIMENSIONS
    }


def overall_readiness(theory: int | None, coding: int | None) -> int | None:
    """Theory and coding count equally once the user has tried both."""
    scores = [score for score in (theory, coding) if score is not None]
    return round(sum(scores) / len(scores)) if scores else None


def _progress(
    scored: list[dict[str, Any]],
    topics: dict[str, dict[str, Any]],
) -> dict[str, Any] | None:
    if len(scored) < 2 or not topics:
        return None

    first = int(scored[-1]["overall"])
    latest = int(scored[0]["overall"])

    strongest = max(topics, key=lambda key: topics[key]["score"])
    weakest = min(topics, key=lambda key: topics[key]["score"])

    return {
        "first_score": first,
        "latest_score": latest,
        "strongest": _label(strongest),
        "most_improved": _label(strongest),
        "practise_next": _label(weakest),
    }


def _label(topic_id: str) -> str:
    try:
        _, found = resolve(topic_id)
    except Exception:
        return topic_id
    return found.label


def _weakest_dimension(row: dict[str, Any]) -> str:
    scores = {name: float(row[name] or 0) for name in DIMENSIONS}
    return min(scores, key=lambda name: scores[name])


def _all_topics(scored: dict[str, dict[str, Any]]) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for level in catalog():
        for topic in level.topics:
            found = scored.get(topic.id)
            out.append(
                {
                    "id": topic.id,
                    "name": topic.label,
                    "covers": topic.covers,
                    "difficulty": level.id,
                    "status": topic_status(found["score"] if found else None),
                    "score": found["score"] if found else None,
                }
            )
    return out


def _recent(row: dict[str, Any]) -> dict[str, Any]:
    when = row["completed_at"] or row["started_at"]
    return {
        "session_id": row["id"],
        "title": session_title(
            str(row["mode"]), row["topic"], str(row["difficulty"]), str(row["round"])
        ),
        "date": when.isoformat() if when is not None else None,
        "questions": int(row["answered_count"]),
        "score": int(row["overall"])
        if row["overall"] is not None and not row["all_skipped"]
        else None,
    }


def _recommendation(
    topics: dict[str, dict[str, Any]],
    sessions: list[dict[str, Any]],
) -> dict[str, Any] | None:
    if not topics:
        return None

    topic_id = min(topics, key=lambda key: topics[key]["score"])
    try:
        level, found = resolve(topic_id)
    except Exception:
        return None

    questions = get_settings().free_questions_per_session
    weakest = topics[topic_id]["weakest"]

    return {
        "topic_id": found.id,
        "topic_name": found.label,
        "reason": _reason(topics[topic_id]["score"], weakest),
        "difficulty": level.id,
        "question_count": questions,
        "minutes": SESSION_MINUTES.get(questions, questions * 4),
    }


def _reason(score: int, weakest: str) -> str:
    label = weakest.capitalize()
    if score < NEEDS_WORK_BELOW:
        return f"Your weakest topic so far, and {label} scored lowest within it."
    return f"Your lowest-scoring topic so far. {label} is what pulled it down."
