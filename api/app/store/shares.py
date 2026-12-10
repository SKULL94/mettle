import re
import secrets
import string
from dataclasses import dataclass
from typing import Any

from ..providers.base import CODING_DIMENSIONS
from ..share.content import ScoreCard
from . import pool
from .summary import DIMENSIONS, level_label, topic_name

ID_ALPHABET = string.ascii_letters + string.digits
ID_LENGTH = 10
ID_PATTERN = re.compile(rf"^[A-Za-z0-9]{{{ID_LENGTH}}}$")


class SharesUnavailable(Exception):
    pass


class UnknownSession(Exception):
    pass


class SessionNotFinished(Exception):
    pass


@dataclass(frozen=True)
class ActiveShare:
    share_id: str
    owner_id: str
    card: ScoreCard | None


def new_id() -> str:
    return "".join(secrets.choice(ID_ALPHABET) for _ in range(ID_LENGTH))


def looks_valid(share_id: str) -> bool:
    return bool(ID_PATTERN.match(share_id))


def card_from(row: dict[str, Any]) -> ScoreCard | None:
    if row["session_id"] is None or row["overall"] is None:
        return None
    is_coding = row["round"] == "coding"
    scores = row["scores"] or {} if is_coding else row
    return ScoreCard(
        share_id=str(row["id"]),
        topic="Coding round" if is_coding else topic_name(str(row["mode"]), row["topic"]),
        level=level_label(str(row["difficulty"])),
        overall=int(row["overall"]),
        dimensions=tuple(
            (name, int(scores.get(name) or 0))
            for name in (CODING_DIMENSIONS if is_coding else DIMENSIONS)
        ),
        round="coding" if is_coding else "interview",
        questions=int(row["total"] or row["answered_count"] or 0),
    )


def _require_pool() -> None:
    if not pool.enabled():
        raise SharesUnavailable("sharing needs the database")


async def share_session(user_id: str, session_id: str) -> ActiveShare:
    _require_pool()

    async with pool.connection() as handle, handle.transaction():
        found = await handle.execute(
            "select completed_at, overall from public.sessions where id = %s and user_id = %s",
            (session_id, user_id),
        )
        session = await found.fetchone()
        if session is None:
            raise UnknownSession(session_id)
        if session["completed_at"] is None or session["overall"] is None:
            raise SessionNotFinished(session_id)

        saved = await handle.execute(
            """
            insert into public.shares (id, user_id, session_id)
            values (%s, %s, %s)
            on conflict (session_id) do update set revoked_at = null
            returning id
            """,
            (new_id(), user_id, session_id),
        )
        row = await saved.fetchone()

    share = await active(str(row["id"]))
    if share is None:
        raise UnknownSession(session_id)
    return share


async def share_invite(user_id: str) -> ActiveShare:
    _require_pool()

    async with pool.connection() as handle:
        saved = await handle.execute(
            """
            insert into public.shares (id, user_id, session_id)
            values (%s, %s, null)
            on conflict (user_id) where session_id is null
            do update set revoked_at = null
            returning id
            """,
            (new_id(), user_id),
        )
        row = await saved.fetchone()

    return ActiveShare(share_id=str(row["id"]), owner_id=user_id, card=None)


async def revoke(user_id: str, share_id: str) -> bool:
    _require_pool()

    async with pool.connection() as handle:
        found = await handle.execute(
            """
            update public.shares
               set revoked_at = coalesce(revoked_at, now())
             where id = %s and user_id = %s
            returning id
            """,
            (share_id, user_id),
        )
        return await found.fetchone() is not None


async def active(share_id: str) -> ActiveShare | None:
    if not pool.enabled() or not looks_valid(share_id):
        return None

    async with pool.connection() as handle:
        found = await handle.execute(
            """
            select sh.id, sh.user_id, sh.session_id,
                   s.mode, s.round, s.scores, s.topic, s.difficulty, s.overall, s.answered_count,
                   s.correctness, s.depth, s.clarity, s.structure,
                   (select max(t.total) from public.turns t where t.session_id = s.id) as total
              from public.shares sh
              left join public.sessions s on s.id = sh.session_id
             where sh.id = %s and sh.revoked_at is null
            """,
            (share_id,),
        )
        row = await found.fetchone()

    if row is None:
        return None
    return ActiveShare(share_id=str(row["id"]), owner_id=str(row["user_id"]), card=card_from(row))


async def record_visit(share_id: str) -> None:
    if not pool.enabled():
        return

    async with pool.connection() as handle:
        await handle.execute(
            "update public.shares set visit_count = visit_count + 1 where id = %s",
            (share_id,),
        )
