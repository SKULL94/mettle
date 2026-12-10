import logging
import math
from dataclasses import dataclass
from datetime import UTC, datetime

from ..config import get_settings
from ..graph.state import Round
from . import pool

log = logging.getLogger("mettle.quota")

CENTS_PER_QUESTION = {
    "claude-haiku-4-5": 1,
    "claude-sonnet-5": 5,
}
DEFAULT_CENTS_PER_QUESTION = 5
# Grading code reads and writes more than grading a spoken answer.
CODING_COST_FACTOR = 1.6

WELCOME_REASON = "welcome"

BONUS_SQL = """
(select coalesce(sum(amount), 0) from public.credit_grants where user_id = %s)
"""


@dataclass(frozen=True)
class Allowance:
    base: int
    bonus: int
    used: int
    welcome: bool = False

    @property
    def total(self) -> int:
        return self.base + self.bonus

    @property
    def remaining(self) -> int:
        return max(self.total - self.used, 0)


class QuotaExceeded(Exception):
    pass


class SpendCapReached(Exception):
    pass


def estimate_cents(question_count: int, round: Round = "interview") -> int:
    model = get_settings().anthropic_model
    per_question = next(
        (cents for prefix, cents in CENTS_PER_QUESTION.items() if model.startswith(prefix)),
        DEFAULT_CENTS_PER_QUESTION,
    )
    if round == "coding":
        per_question = math.ceil(per_question * CODING_COST_FACTOR)
    return question_count * per_question


def _period() -> str:
    return datetime.now(UTC).strftime("%Y-%m")


async def reserve(user_id: str, question_count: int, round: Round = "interview") -> None:
    if not pool.enabled():
        return

    settings = get_settings()
    estimate = estimate_cents(question_count, round)

    if await remaining(user_id) == 0:
        raise QuotaExceeded("you have used all of your free interviews")

    async with pool.connection() as handle, handle.transaction():
        spend = await handle.execute(
            """
            insert into public.monthly_spend (period, cents)
            values (%s, %s)
            on conflict (period) do update
               set cents = monthly_spend.cents + excluded.cents,
                   updated_at = now()
            returning cents
            """,
            (_period(), estimate),
        )
        row = await spend.fetchone()
        if row is not None and int(row["cents"]) > settings.monthly_spend_cap_cents:
            log.error(
                "monthly spend cap reached: %s > %s cents",
                row["cents"],
                settings.monthly_spend_cap_cents,
            )
            raise SpendCapReached("the service is at its monthly budget, try again later")


async def consume(user_id: str) -> None:
    if not pool.enabled():
        return

    settings = get_settings()

    async with pool.connection() as handle:
        claimed = await handle.execute(
            f"""
            insert into public.user_quota (user_id, sessions_used, session_limit)
            values (%s, 1, %s)
            on conflict (user_id) do update
               set sessions_used = user_quota.sessions_used + 1,
                   updated_at = now()
             where user_quota.sessions_used < user_quota.session_limit + {BONUS_SQL}
            returning sessions_used, session_limit
            """,
            (user_id, settings.free_sessions_per_user, user_id),
        )
        if await claimed.fetchone() is None:
            raise QuotaExceeded("you have used all of your free interviews")


async def allowance(user_id: str) -> Allowance | None:
    if not pool.enabled():
        return None

    async with pool.connection() as handle:
        found = await handle.execute(
            f"""
            select (select session_limit from public.user_quota where user_id = %s) as base,
                   (select sessions_used from public.user_quota where user_id = %s) as used,
                   {BONUS_SQL} as bonus,
                   exists (select 1 from public.credit_grants
                            where user_id = %s and reason = %s) as welcome
            """,
            (user_id, user_id, user_id, user_id, WELCOME_REASON),
        )
        row = await found.fetchone()

    return Allowance(
        base=int(row["base"]) if row["base"] is not None else get_settings().free_sessions_per_user,
        bonus=int(row["bonus"] or 0),
        used=int(row["used"] or 0),
        welcome=bool(row["welcome"]),
    )


async def grant_welcome(user_id: str) -> None:
    if not pool.enabled():
        return

    settings = get_settings()

    async with pool.connection() as handle:
        await handle.execute(
            """
            insert into public.credit_grants (user_id, amount, reason)
            select u.id, %s, %s
              from auth.users u
             where u.id = %s
               and u.created_at >= %s::date
            on conflict (user_id) where reason = 'welcome' do nothing
            """,
            (
                settings.welcome_grant_amount,
                WELCOME_REASON,
                user_id,
                settings.welcome_grant_since,
            ),
        )


async def grant_welcome_quietly(user_id: str) -> None:
    try:
        await grant_welcome(user_id)
    except Exception:
        log.exception("could not grant the welcome interview")


async def limit(user_id: str) -> int:
    found = await allowance(user_id)
    return found.total if found is not None else get_settings().free_sessions_per_user


async def remaining(user_id: str) -> int | None:
    found = await allowance(user_id)
    return found.remaining if found is not None else None
