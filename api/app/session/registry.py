import asyncio
import contextlib
import logging
import time
import uuid
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from typing import Any

from langgraph.types import Command

from ..graph.state import Round, initial_state, question_event
from . import bus
from .emitter import SessionEmitter

log = logging.getLogger("mettle.registry")

IDLE_TTL_SECONDS = 2 * 60 * 60
SWEEP_INTERVAL_SECONDS = 10 * 60


class SessionConflict(Exception):
    pass


class UnknownSession(Exception):
    pass


_graph: Any = None
_handles: dict[str, "SessionHandle"] = {}


def thread_id(user_id: str, session_id: str) -> str:
    return f"{user_id}:{session_id}"


def set_graph(graph: Any) -> None:
    global _graph
    _graph = graph


def graph() -> Any:
    if _graph is None:
        raise RuntimeError("graph is not configured")
    return _graph


@dataclass
class SessionHandle:
    session_id: str
    topic: str
    difficulty: str
    question_total: int
    user_id: str
    emitter: SessionEmitter
    started: bool = False
    finished: bool = False
    lock: asyncio.Lock = field(default_factory=asyncio.Lock)
    inbox: asyncio.Queue[Any] = field(default_factory=asyncio.Queue)
    consumed: set[str] = field(default_factory=set)
    worker: asyncio.Task[None] | None = None
    topic_plan: list[str] = field(default_factory=list)
    round: Round = "interview"
    coding_questions: list[dict[str, Any]] = field(default_factory=list)
    busy: bool = False
    last_active: float = field(default_factory=time.monotonic)

    def touch(self) -> None:
        self.last_active = time.monotonic()

    @property
    def config(self) -> dict[str, Any]:
        return {"configurable": {"thread_id": thread_id(self.user_id, self.session_id)}}

    async def snapshot(self) -> dict[str, Any]:
        state = await graph().aget_state(self.config)
        return dict(state.values or {})

    async def attach(self) -> None:
        async with self.lock:
            self.touch()
            if self.finished:
                await self.emitter.close()
                return

            if not self.started:
                self.started = True
                self.worker = asyncio.create_task(self._drain())
                await self.inbox.put(
                    initial_state(
                        session_id=self.session_id,
                        user_id=self.user_id,
                        topic=self.topic,
                        difficulty=self.difficulty,
                        question_total=self.question_total,
                        topic_plan=self.topic_plan,
                        round=self.round,
                        coding_questions=self.coding_questions,
                    )
                )
                return

            if self.worker is None or self.worker.done():
                self.worker = asyncio.create_task(self._drain())

            await self._replay_pending()

    async def _replay_pending(self) -> None:
        values = await self.snapshot()
        pending = values.get("pending")
        if pending is None:
            return

        await self.emitter.emit(
            "turn.started",
            {
                "index": pending["index"],
                "total": pending["total"],
                "kind": pending["kind"],
                "reason": pending["reason"],
                "topic": self.topic,
            },
        )
        await self.emitter.emit(
            "question.done",
            question_event(pending),
        )

    async def submit(
        self,
        turn_id: str,
        answer: str | dict[str, Any],
        on_accept: Callable[[], Awaitable[None]] | None = None,
    ) -> None:
        """Queue an answer for the pending question.

        `on_accept` runs only once the answer is known to be new and to match the
        pending question, and before it is queued: if it raises, nothing is queued.
        Duplicates and stale submissions return without calling it.
        """
        async with self.lock:
            self.touch()
            if self.finished or turn_id in self.consumed:
                return

            values = await self.snapshot()
            pending = values.get("pending")

            if pending is None or pending["question_id"] != turn_id:
                history = values.get("history") or []
                if any(turn["question_id"] == turn_id for turn in history):
                    return
                raise SessionConflict("turn_id does not match the pending question")

            if on_accept is not None:
                await on_accept()

            self.consumed.add(turn_id)
            await self.inbox.put(Command(resume=answer))

    async def _drain(self) -> None:
        while True:
            payload = await self.inbox.get()
            self.busy = True
            try:
                await graph().ainvoke(payload, self.config)
            except asyncio.CancelledError:
                raise
            except Exception as exc:
                self.busy = False
                await self.emitter.emit(
                    "error",
                    {
                        "code": "graph_failed",
                        "message": str(exc) or "the interview could not continue",
                        "retryable": True,
                    },
                )
                continue

            self.busy = False
            self.touch()
            values = await self.snapshot()
            if values.get("scorecard") is not None:
                self.finished = True
                await self.emitter.close()
                _forget(self)
                return


async def create(
    topic: str,
    difficulty: str,
    question_count: int,
    user_id: str,
    topic_plan: list[str] | None = None,
    round: Round = "interview",
    coding_questions: list[dict[str, Any]] | None = None,
) -> SessionHandle:
    session_id = f"sesn_{uuid.uuid4().hex[:16]}"
    handle = SessionHandle(
        session_id=session_id,
        topic=topic,
        difficulty=difficulty,
        question_total=question_count,
        user_id=user_id,
        emitter=bus.register(session_id),
        topic_plan=list(topic_plan or []),
        round=round,
        coding_questions=list(coding_questions or []),
    )
    _handles[session_id] = handle
    return handle


async def get(session_id: str, user_id: str) -> SessionHandle:
    handle = _handles.get(session_id)
    if handle is not None:
        if handle.user_id != user_id:
            raise UnknownSession(session_id)
        return handle

    state = await graph().aget_state(
        {"configurable": {"thread_id": thread_id(user_id, session_id)}}
    )
    values = dict(state.values or {})
    if not values.get("topic"):
        raise UnknownSession(session_id)

    history = values.get("history") or []
    finished = values.get("scorecard") is not None
    handle = SessionHandle(
        session_id=session_id,
        topic=str(values["topic"]),
        difficulty=str(values.get("difficulty") or "medium"),
        question_total=int(values.get("question_total") or 0),
        user_id=user_id,
        # A finished session only serves reads from the checkpoint, so it gets a
        # throwaway emitter and is not kept in memory.
        emitter=SessionEmitter() if finished else bus.register(session_id),
        started=True,
        finished=finished,
        consumed={str(turn["question_id"]) for turn in history},
        # Interviews already in progress when rounds were added have none saved.
        round=values.get("round") or "interview",
    )
    if not finished:
        _handles[session_id] = handle
    return handle


def _forget(handle: SessionHandle) -> None:
    """Drop a handle from memory without touching its worker.

    Safe to call from inside the handle's own worker. The checkpoint keeps the
    session, so `get` can rebuild the handle later if it is asked for again.
    """
    if _handles.get(handle.session_id) is handle:
        del _handles[handle.session_id]
    bus.forget(handle.session_id)


async def _evict(handle: SessionHandle) -> None:
    _forget(handle)
    if handle.worker is not None:
        handle.worker.cancel()
        with contextlib.suppress(asyncio.CancelledError):
            await handle.worker
    await handle.emitter.close()


async def evict_idle(now: float | None = None) -> int:
    now = time.monotonic() if now is None else now
    stale = [
        handle
        for handle in list(_handles.values())
        if not handle.busy
        and not handle.lock.locked()
        and now - handle.last_active > IDLE_TTL_SECONDS
    ]
    for handle in stale:
        await _evict(handle)
    return len(stale)


async def sweep_idle() -> None:
    while True:
        await asyncio.sleep(SWEEP_INTERVAL_SECONDS)
        try:
            evicted = await evict_idle()
        except Exception:
            log.exception("idle session sweep failed")
            continue
        if evicted:
            log.info("evicted idle sessions count=%s live=%s", evicted, len(_handles))


async def close_all() -> None:
    for handle in list(_handles.values()):
        await _evict(handle)


async def remove(session_id: str) -> None:
    handle = _handles.pop(session_id, None)
    if handle is not None and handle.worker is not None:
        handle.worker.cancel()
        with contextlib.suppress(asyncio.CancelledError):
            await handle.worker
    await bus.drop(session_id)
