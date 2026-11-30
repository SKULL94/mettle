import logging

from . import pool

log = logging.getLogger("mettle.feedback")

DAILY_LIMIT = 20


class FeedbackUnavailable(Exception):
    pass


class FeedbackLimitReached(Exception):
    pass


async def submit(*, user_id: str, kind: str, message: str, app_version: str | None) -> None:
    if not pool.enabled():
        raise FeedbackUnavailable

    async with pool.connection() as handle, handle.transaction():
        cursor = await handle.execute(
            """
            select count(*) as sent
              from public.feedback
             where user_id = %s and created_at > now() - interval '1 day'
            """,
            (user_id,),
        )
        row = await cursor.fetchone()
        if row is not None and int(row["sent"]) >= DAILY_LIMIT:
            raise FeedbackLimitReached

        await handle.execute(
            """
            insert into public.feedback (user_id, kind, message, app_version)
            values (%s, %s, %s, %s)
            """,
            (user_id, kind, message, app_version),
        )

    log.info("feedback kind=%s user=%s", kind, user_id)


async def save(*, session_id: str, user_id: str, helpful: bool, comment: str | None) -> bool:
    if not pool.enabled():
        return True

    async with pool.connection() as handle:
        cursor = await handle.execute(
            """
            insert into public.session_feedback (session_id, user_id, helpful, comment)
            select s.id, s.user_id, %s, %s
              from public.sessions s
             where s.id = %s and s.user_id = %s
            on conflict (session_id) do update
               set helpful    = excluded.helpful,
                   comment    = coalesce(excluded.comment, public.session_feedback.comment),
                   updated_at = now()
            returning session_id
            """,
            (helpful, comment, session_id, user_id),
        )
        row = await cursor.fetchone()

    if row is None:
        return False

    log.info(
        "rating session=%s helpful=%s commented=%s", session_id, helpful, comment is not None
    )
    return True
