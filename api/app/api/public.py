import logging
from typing import Annotated

from fastapi import APIRouter, Header
from fastapi.responses import HTMLResponse, Response

from ..config import get_settings
from ..share import content, image
from ..store import shares

log = logging.getLogger("mettle.share")

router = APIRouter()

BOT_AGENTS = (
    "linkedinbot",
    "facebookexternalhit",
    "twitterbot",
    "slackbot",
    "whatsapp",
    "telegrambot",
    "discordbot",
    "googlebot",
)

PAGE_CACHE = "public, max-age=300"
IMAGE_CACHE = "public, max-age=86400"


def is_bot(user_agent: str | None) -> bool:
    """Link previews fetch the page too, and shouldn't count as visits."""
    agent = (user_agent or "").lower()
    return any(bot in agent for bot in BOT_AGENTS)


def tags_for(share: shares.ActiveShare | None, share_id: str) -> content.PageTags:
    settings = get_settings()
    base = settings.public_base
    url = content.share_url(base, share_id)

    if share is None:
        return content.PageTags(
            title=content.GENERIC_TITLE,
            description=content.GENERIC_DESCRIPTION,
            url=url,
            image=content.image_url(base, share_id),
            app_url=content.app_url(settings.app_base, None),
        )

    card = share.card
    return content.PageTags(
        title=content.title(card) if card is not None else content.INVITE_TITLE,
        description=content.description(card) if card is not None else content.GENERIC_DESCRIPTION,
        url=url,
        image=content.image_url(base, share_id),
        app_url=content.app_url(settings.app_base, share.share_id),
    )


async def _find(share_id: str) -> shares.ActiveShare | None:
    """A share that fails to load gets the generic page, never an error."""
    try:
        return await shares.active(share_id)
    except Exception:
        log.exception("could not load share")
        return None


@router.get("/s/{share_id}", response_class=HTMLResponse)
async def share_page(
    share_id: str,
    user_agent: Annotated[str | None, Header()] = None,
) -> HTMLResponse:
    share = await _find(share_id)

    if share is not None and not is_bot(user_agent):
        try:
            await shares.record_visit(share.share_id)
        except Exception:
            log.exception("could not count a share visit")

    return HTMLResponse(
        content.page_html(tags_for(share, share_id)),
        headers={"Cache-Control": PAGE_CACHE},
    )


@router.get("/s/{share_id}/og.png")
async def share_image(share_id: str) -> Response:
    share = await _find(share_id)
    body = (
        image.render_card(share.card)
        if share is not None and share.card is not None
        else image.default_png()
    )
    return Response(body, media_type="image/png", headers={"Cache-Control": IMAGE_CACHE})
