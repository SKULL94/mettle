import json
import random
from collections.abc import AsyncIterator, Awaitable, Callable
from typing import Any

from fastapi import APIRouter, HTTPException, Response, status
from sse_starlette.sse import EventSourceResponse

from ...auth.deps import CurrentPrincipal, CurrentUser
from ...config import get_settings
from ...data.catalog import MIXED_TOPIC, UnknownTopic, catalog, resolve, topic_ids_for_level
from ...providers.factory import ProviderNotConfigured, get_provider
from ...schemas.wire import (
    AnswerRequest,
    AppFeedbackRequest,
    CatalogResponse,
    CreateSessionRequest,
    CreateSessionResponse,
    DifficultyOut,
    FeedbackRequest,
    MetaResponse,
    ScorecardResponse,
    SessionStateResponse,
    SkipRequest,
    SummaryResponse,
    TopicOut,
)
from ...session import registry
from ...store import account, feedback, progress, quota, summary

router = APIRouter()


async def _handle(session_id: str, user_id: str) -> registry.SessionHandle:
    try:
        return await registry.get(session_id, user_id)
    except registry.UnknownSession:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "unknown session") from None


@router.get("/meta", response_model=MetaResponse)
async def meta() -> MetaResponse:
    settings = get_settings()
    return MetaResponse(
        version=settings.version,
        model=settings.anthropic_model,
        configured=settings.has_api_key,
    )


@router.get("/me/summary", response_model=SummaryResponse)
async def me_summary(principal: CurrentPrincipal) -> SummaryResponse:
    built = await summary.build(principal.id)
    return SummaryResponse.model_validate(
        {**built, "first_name": principal.first_name}
    )


@router.delete("/me", status_code=status.HTTP_204_NO_CONTENT)
async def delete_account(user_id: CurrentUser) -> Response:
    try:
        await account.delete(user_id)
    except account.IdentityDeleteFailed:
        raise HTTPException(
            status.HTTP_502_BAD_GATEWAY,
            "your interviews were deleted but the account could not be removed",
        ) from None
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.post("/feedback", status_code=status.HTTP_204_NO_CONTENT)
async def send_feedback(body: AppFeedbackRequest, user_id: CurrentUser) -> Response:
    message = body.message.strip()
    if not message:
        raise HTTPException(status.HTTP_422_UNPROCESSABLE_ENTITY, "feedback is empty")

    try:
        await feedback.submit(
            user_id=user_id, kind=body.kind, message=message, app_version=body.app_version
        )
    except feedback.FeedbackUnavailable:
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE, "feedback storage is not configured"
        ) from None
    except feedback.FeedbackLimitReached:
        raise HTTPException(
            status.HTTP_429_TOO_MANY_REQUESTS, "too much feedback today, try again tomorrow"
        ) from None
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/topics", response_model=CatalogResponse)
async def topics() -> CatalogResponse:
    return CatalogResponse(
        difficulties=[
            DifficultyOut(
                id=level.id,
                label=level.label,
                seniority=level.seniority,
                topics=[
                    TopicOut(id=t.id, label=t.label, covers=t.covers)
                    for t in level.topics
                ],
            )
            for level in catalog()
        ]
    )


@router.post(
    "/sessions",
    response_model=CreateSessionResponse,
    status_code=status.HTTP_201_CREATED,
)
async def create_session(
    body: CreateSessionRequest,
    user_id: CurrentUser,
) -> CreateSessionResponse:
    try:
        get_provider()
    except ProviderNotConfigured as exc:
        raise HTTPException(
            status.HTTP_503_SERVICE_UNAVAILABLE, str(exc)
        ) from None

    try:
        difficulty, topic_plan = _plan_topics(body)
    except UnknownTopic as exc:
        raise HTTPException(
            status.HTTP_400_BAD_REQUEST, f"unknown topic or level: {exc}"
        ) from None

    question_count = get_settings().free_questions_per_session

    try:
        await quota.reserve(user_id, question_count)
    except quota.QuotaExceeded as exc:
        raise HTTPException(status.HTTP_402_PAYMENT_REQUIRED, str(exc)) from None
    except quota.SpendCapReached as exc:
        raise HTTPException(status.HTTP_503_SERVICE_UNAVAILABLE, str(exc)) from None

    handle = await registry.create(
        topic=body.topic,
        difficulty=difficulty,
        question_count=question_count,
        user_id=user_id,
        topic_plan=topic_plan,
    )
    return CreateSessionResponse(
        session_id=handle.session_id,
        first_turn_url=f"/v1/sessions/{handle.session_id}/turns/stream",
    )


def _plan_topics(body: CreateSessionRequest) -> tuple[str, list[str]]:
    if body.topic != MIXED_TOPIC:
        level, _ = resolve(body.topic)
        return level.id, []

    difficulty = body.difficulty or ""
    topics = topic_ids_for_level(difficulty)
    count = get_settings().free_questions_per_session
    picked = random.sample(topics, min(count, len(topics)))
    while len(picked) < count:
        picked.append(random.choice(topics))
    return difficulty, picked


@router.get("/sessions/{session_id}", response_model=SessionStateResponse)
async def get_session(session_id: str, user_id: CurrentUser) -> SessionStateResponse:
    handle = await _handle(session_id, user_id)
    values = await handle.snapshot()
    return SessionStateResponse(
        session_id=session_id,
        topic=handle.topic,
        question_total=handle.question_total,
        asked_count=int(values.get("asked_count") or 0),
        questions_remaining=int(values.get("questions_remaining") or handle.question_total),
        pending=values.get("pending"),
        history=list(values.get("history") or []),
        finished=handle.finished,
    )


@router.get("/sessions/{session_id}/turns/stream")
async def stream_turns(session_id: str, user_id: CurrentUser) -> EventSourceResponse:
    handle = await _handle(session_id, user_id)
    await handle.attach()

    async def publisher() -> AsyncIterator[dict[str, Any]]:
        async for event, data in handle.emitter.stream():
            yield {"event": event, "data": json.dumps(data, separators=(",", ":"))}

    return EventSourceResponse(publisher())


@router.post("/sessions/{session_id}/answer", status_code=status.HTTP_202_ACCEPTED)
async def submit_answer(
    session_id: str, body: AnswerRequest, user_id: CurrentUser
) -> Response:
    handle = await _handle(session_id, user_id)

    try:
        await handle.submit(
            body.turn_id, body.answer, on_accept=_charger(handle, user_id)
        )
    except registry.SessionConflict as exc:
        raise HTTPException(status.HTTP_409_CONFLICT, str(exc)) from None
    return Response(status_code=status.HTTP_202_ACCEPTED)


def _charger(
    handle: registry.SessionHandle, user_id: str
) -> Callable[[], Awaitable[None]]:
    """Records the submission, and books the free credit on the first one.

    Passed to `submit` so it runs only for an answer that will actually be
    queued: a rejected (409) or duplicate submission never costs a credit.
    """

    async def charge() -> None:
        await _count_submission(handle, user_id)

    return charge


async def _count_submission(
    handle: registry.SessionHandle, user_id: str
) -> None:
    first = await progress.record_answer(
        session_id=handle.session_id,
        user_id=user_id,
        topic=handle.topic,
        difficulty=handle.difficulty,
        mode="quick_check" if handle.topic == MIXED_TOPIC else "topic",
    )
    if not first:
        return

    try:
        await quota.consume(user_id)
    except quota.QuotaExceeded as exc:
        raise HTTPException(status.HTTP_402_PAYMENT_REQUIRED, str(exc)) from None


@router.post("/sessions/{session_id}/skip", status_code=status.HTTP_202_ACCEPTED)
async def skip_question(
    session_id: str, body: SkipRequest, user_id: CurrentUser
) -> Response:
    handle = await _handle(session_id, user_id)

    try:
        await handle.submit(body.turn_id, "", on_accept=_charger(handle, user_id))
    except registry.SessionConflict as exc:
        raise HTTPException(status.HTTP_409_CONFLICT, str(exc)) from None
    return Response(status_code=status.HTTP_202_ACCEPTED)


@router.get("/sessions/{session_id}/scorecard", response_model=ScorecardResponse)
async def get_scorecard(session_id: str, user_id: CurrentUser) -> ScorecardResponse:
    handle = await _handle(session_id, user_id)
    values = await handle.snapshot()
    scorecard = values.get("scorecard")
    if scorecard is None:
        raise HTTPException(status.HTTP_409_CONFLICT, "the interview is not finished")
    return ScorecardResponse.model_validate(scorecard)


@router.post("/sessions/{session_id}/feedback", status_code=status.HTTP_204_NO_CONTENT)
async def rate_session(
    session_id: str, body: FeedbackRequest, user_id: CurrentUser
) -> Response:
    comment = (body.comment or "").strip() or None
    saved = await feedback.save(
        session_id=session_id, user_id=user_id, helpful=body.helpful, comment=comment
    )
    if not saved:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "unknown session")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.delete("/sessions/{session_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_session(session_id: str, user_id: CurrentUser) -> Response:
    await _handle(session_id, user_id)
    await registry.remove(session_id)
    return Response(status_code=status.HTTP_204_NO_CONTENT)
