import logging
from datetime import UTC, datetime, timedelta
from typing import Literal

from ..config import get_settings
from . import pool, shares

log = logging.getLogger("mettle.referrals")

REFERRER_REASON = "referral_referrer"

Rejection = Literal["invalid_ref", "self_referral", "already_referred", "not_new_account"]
Outcome = Literal["credited", "capped"]


class ReferralsUnavailable(Exception):
    pass


class ClaimRejected(Exception):
    def __init__(self, reason: Rejection) -> None:
        super().__init__(reason)
        self.reason: Rejection = reason


def rejection(
    *,
    referrer_id: str | None,
    claimant_id: str,
    account_created_at: datetime | None,
    finished_sessions: int,
    already_referred: bool,
    now: datetime,
    max_account_age: timedelta,
) -> Rejection | None:
    if referrer_id is None:
        return "invalid_ref"
    if referrer_id == claimant_id:
        return "self_referral"
    if already_referred:
        return "already_referred"
    if account_created_at is None or now - account_created_at > max_account_age:
        return "not_new_account"
    if finished_sessions > 0:
        return "not_new_account"
    return None


def outcome(credited_this_month: int, monthly_cap: int) -> Outcome:
    return "credited" if credited_this_month < monthly_cap else "capped"


async def claim(user_id: str, ref: str) -> None:
    if not pool.enabled():
        raise ReferralsUnavailable("referrals need the database")

    share = await shares.active(ref)
    settings = get_settings()

    async with pool.connection() as handle:
        found = await handle.execute(
            """
            select (select created_at from auth.users where id = %s) as created_at,
                   (select count(*) from public.sessions
                     where user_id = %s and completed_at is not null) as finished,
                   exists (select 1 from public.referrals
                            where referred_user_id = %s) as referred
            """,
            (user_id, user_id, user_id),
        )
        row = await found.fetchone()

        reason = rejection(
            referrer_id=share.owner_id if share is not None else None,
            claimant_id=user_id,
            account_created_at=row["created_at"],
            finished_sessions=int(row["finished"] or 0),
            already_referred=bool(row["referred"]),
            now=datetime.now(UTC),
            max_account_age=timedelta(days=settings.referral_new_account_days),
        )
        if reason is not None or share is None:
            raise ClaimRejected(reason or "invalid_ref")

        inserted = await handle.execute(
            """
            insert into public.referrals (share_id, referrer_user_id, referred_user_id)
            values (%s, %s, %s)
            on conflict (referred_user_id) do nothing
            returning id
            """,
            (share.share_id, share.owner_id, user_id),
        )
        if await inserted.fetchone() is None:
            raise ClaimRejected("already_referred")

    log.info("referral claimed share=%s", share.share_id)


async def settle(user_id: str) -> Outcome | None:
    if not pool.enabled():
        return None

    settings = get_settings()

    async with pool.connection() as handle, handle.transaction():
        found = await handle.execute(
            """
            select r.id, r.referrer_user_id
              from public.referrals r
             where r.referred_user_id = %s
               and r.status = 'pending'
               and exists (select 1 from public.sessions s
                            where s.user_id = r.referred_user_id
                              and s.completed_at is not null)
               for update of r
            """,
            (user_id,),
        )
        referral = await found.fetchone()
        if referral is None:
            return None

        referrer = str(referral["referrer_user_id"])
        await handle.execute(
            "select pg_advisory_xact_lock(hashtext(%s))", (f"referrals:{referrer}",)
        )

        counted = await handle.execute(
            """
            select count(*) as credited
              from public.referrals
             where referrer_user_id = %s
               and status = 'credited'
               and credited_at >= date_trunc('month', now() at time zone 'utc') at time zone 'utc'
            """,
            (referrer,),
        )
        credited = int((await counted.fetchone())["credited"])
        result = outcome(credited, settings.referral_monthly_cap)

        if result == "credited":
            await handle.execute(
                """
                insert into public.credit_grants (user_id, amount, reason, source_id)
                values (%s, %s, %s, %s)
                on conflict (user_id, reason, source_id) do nothing
                """,
                (referrer, settings.referral_reward_referrer, REFERRER_REASON, referral["id"]),
            )

        await handle.execute(
            "update public.referrals set status = %s, credited_at = now() where id = %s",
            (result, referral["id"]),
        )

    log.info("referral settled id=%s outcome=%s", referral["id"], result)
    return result


async def settle_quietly(user_id: str) -> None:
    try:
        await settle(user_id)
    except Exception:
        log.exception("could not settle a referral")
