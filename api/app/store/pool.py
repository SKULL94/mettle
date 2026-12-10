import logging
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from typing import Any

from ..config import Settings

log = logging.getLogger("mettle.store")

_pool: Any = None


async def open_pool(settings: Settings) -> None:
    global _pool

    if settings.checkpoint_backend != "postgres":
        log.warning("DATABASE_URL is not postgres, so quotas and result persistence are disabled")
        return

    from psycopg.rows import dict_row
    from psycopg_pool import AsyncConnectionPool

    kwargs: dict[str, Any] = {"autocommit": True, "row_factory": dict_row}
    if settings.pg_disable_prepared_statements:
        kwargs["prepare_threshold"] = None

    pool = AsyncConnectionPool(
        conninfo=settings.postgres_dsn,
        min_size=settings.pg_pool_min,
        max_size=settings.pg_pool_max,
        kwargs=kwargs,
        open=False,
    )
    await pool.open(wait=True, timeout=15)
    _pool = pool
    await _migrate()
    log.info("store pool open")


async def close_pool() -> None:
    global _pool

    if _pool is not None:
        await _pool.close()
        _pool = None


def enabled() -> bool:
    return _pool is not None


@asynccontextmanager
async def connection() -> AsyncIterator[Any]:
    if _pool is None:
        raise RuntimeError("the store pool is not open")
    async with _pool.connection() as handle:
        yield handle


SCHEMA = """
create table if not exists public.user_quota (
  user_id        uuid primary key,
  sessions_used  int  not null default 0,
  session_limit  int  not null default 3,
  updated_at     timestamptz not null default now()
);

create table if not exists public.monthly_spend (
  period         text primary key,
  cents          int  not null default 0,
  updated_at     timestamptz not null default now()
);

alter table public.user_quota    enable row level security;
alter table public.monthly_spend enable row level security;

create table if not exists public.sessions (
  id            text primary key,
  user_id       uuid not null references auth.users on delete cascade,
  topic         text not null,
  difficulty    text not null,
  model         text not null,
  overall       int  not null,
  correctness   int  not null,
  depth         int  not null,
  clarity       int  not null,
  structure     int  not null,
  missing       jsonb not null default '[]',
  completed_at  timestamptz not null default now()
);

create table if not exists public.turns (
  id            bigint generated always as identity primary key,
  session_id    text not null references public.sessions on delete cascade,
  ordinal       int  not null,
  position      int  not null,
  question_id   text not null,
  question      text not null,
  total         int  not null,
  kind          text not null,
  reason        text,
  answer        text not null default '',
  correctness   int,
  depth         int,
  clarity       int,
  structure     int,
  missing       jsonb not null default '[]',
  unique (session_id, ordinal)
);

alter table public.sessions
  add column if not exists difficulty     text,
  add column if not exists model          text,
  add column if not exists overall        int,
  add column if not exists correctness    int,
  add column if not exists depth          int,
  add column if not exists clarity        int,
  add column if not exists structure      int,
  add column if not exists missing        jsonb not null default '[]',
  add column if not exists mode           text not null default 'topic',
  add column if not exists answered_count int not null default 0,
  add column if not exists started_at     timestamptz not null default now(),
  add column if not exists round          text not null default 'interview'
    check (round in ('interview', 'coding')),
  add column if not exists scores         jsonb;

alter table public.sessions
  alter column topic        drop not null,
  alter column overall      drop not null,
  alter column correctness  drop not null,
  alter column depth        drop not null,
  alter column clarity      drop not null,
  alter column structure    drop not null,
  alter column completed_at drop not null;

alter table public.turns
  add column if not exists ordinal int,
  add column if not exists topic   text;

alter table public.turns
  add column if not exists key_points    jsonb,
  add column if not exists strong_answer text,
  add column if not exists scores        jsonb,
  add column if not exists details       jsonb;

-- Older databases keyed turns by position, which a follow-up shares with its
-- question, so saving an interview that had a follow-up failed.
do $$
begin
  if (select pg_get_constraintdef(oid) from pg_constraint
       where conrelid = 'public.turns'::regclass and contype = 'p')
     = 'PRIMARY KEY (session_id, "position")' then
    alter table public.turns drop constraint turns_pkey;
  end if;
end $$;

alter table public.turns
  add column if not exists id bigint generated always as identity primary key;

create index if not exists sessions_user_completed_idx
  on public.sessions (user_id, completed_at desc);

create index if not exists sessions_user_answered_idx
  on public.sessions (user_id, completed_at desc)
  where answered_count > 0;

create index if not exists turns_topic_idx
  on public.turns (session_id, topic);

create table if not exists public.session_feedback (
  session_id  text primary key references public.sessions on delete cascade,
  user_id     uuid not null references auth.users on delete cascade,
  helpful     boolean not null,
  comment     text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

alter table public.session_feedback enable row level security;

create table if not exists public.feedback (
  id           bigint generated always as identity primary key,
  user_id      uuid not null references auth.users on delete cascade,
  kind         text not null check (kind in ('bug', 'idea', 'other')),
  message      text not null,
  app_version  text,
  created_at   timestamptz not null default now()
);

create index if not exists feedback_user_created_idx
  on public.feedback (user_id, created_at desc);

alter table public.feedback enable row level security;

alter table public.sessions enable row level security;
alter table public.turns    enable row level security;

drop policy if exists "own sessions" on public.sessions;
create policy "own sessions" on public.sessions
  for select using (auth.uid() = user_id);

drop policy if exists "own turns" on public.turns;
create policy "own turns" on public.turns
  for select using (
    exists (
      select 1 from public.sessions s
      where s.id = turns.session_id and s.user_id = auth.uid()
    )
  );

drop policy if exists "delete own sessions" on public.sessions;
create policy "delete own sessions" on public.sessions
  for delete using (auth.uid() = user_id);

create table if not exists public.credit_grants (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users on delete cascade,
  amount      int  not null check (amount > 0),
  reason      text not null,
  source_id   uuid,
  created_at  timestamptz not null default now(),
  unique (user_id, reason, source_id)
);

alter table public.credit_grants enable row level security;

create unique index if not exists credit_grants_one_welcome_idx
  on public.credit_grants (user_id)
  where reason = 'welcome';

create table if not exists public.shares (
  id           text primary key,
  user_id      uuid not null references auth.users on delete cascade,
  session_id   text references public.sessions on delete cascade,
  created_at   timestamptz not null default now(),
  revoked_at   timestamptz,
  visit_count  int not null default 0,
  unique (session_id)
);

create unique index if not exists shares_one_invite_per_user_idx
  on public.shares (user_id)
  where session_id is null;

alter table public.shares enable row level security;

create table if not exists public.referrals (
  id                uuid primary key default gen_random_uuid(),
  share_id          text not null references public.shares on delete cascade,
  referrer_user_id  uuid not null references auth.users on delete cascade,
  referred_user_id  uuid not null unique references auth.users on delete cascade,
  status            text not null default 'pending',
  created_at        timestamptz not null default now(),
  credited_at       timestamptz
);

create index if not exists referrals_referrer_credited_idx
  on public.referrals (referrer_user_id, credited_at)
  where status = 'credited';

alter table public.referrals enable row level security;

-- LangGraph creates its own tables, which hold answers and answer keys.
do $$
declare
  open_table text;
begin
  for open_table in
    select relname from pg_class
     where relnamespace = 'public'::regnamespace
       and relkind = 'r'
       and relname like 'checkpoint%'
       and not relrowsecurity
  loop
    execute format('alter table public.%I enable row level security', open_table);
  end loop;
end $$;
"""


async def _migrate() -> None:
    async with connection() as handle:
        await handle.execute(SCHEMA)
