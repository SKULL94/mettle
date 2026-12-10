import logging
import random
import time
from functools import lru_cache
from typing import Any, Literal

import httpx
import yaml
from pydantic import BaseModel, Field, ValidationError

from ..config import Settings, get_settings
from .catalog import DIFFICULTY_ORDER, ContentError, _locate

log = logging.getLogger("mettle.coding")

CODING_TOPIC = "coding"
CODING_FILE = "coding_seeds.yaml"
REFRESH_SECONDS = 5 * 60
FETCH_TIMEOUT = 3.0

QuestionType = Literal["write_code", "find_bug"]
ROUND_PLAN: tuple[tuple[QuestionType, int], ...] = (("write_code", 2), ("find_bug", 1))


class CodingQuestion(BaseModel):
    id: str
    level: Literal["easy", "medium", "hard"]
    type: QuestionType
    topic: str
    title: str
    description: str = ""
    file_name: str
    already_in_project: list[str] = Field(default_factory=list)
    error_message: str = ""
    starter_code: str
    must_cover: list[str] = Field(min_length=2, max_length=6)
    strong_answer: str
    follow_up_ideas: list[str] = Field(default_factory=list)
    reviewed: bool = False

    def public(self) -> dict[str, Any]:
        """The parts the candidate may see before answering."""
        return self.model_dump(
            exclude={"must_cover", "strong_answer", "follow_up_ideas", "reviewed"}
        )

    def for_session(self) -> dict[str, Any]:
        """Everything a round needs, so editing the file never changes one in progress."""
        return {
            "public": self.public(),
            "title": self.title,
            "topic": self.topic,
            "must_cover": self.must_cover,
            "strong_answer": self.strong_answer,
            "follow_up_ideas": self.follow_up_ideas,
        }


class CodingUnavailable(Exception):
    pass


def parse(text: str) -> list[CodingQuestion]:
    try:
        entries = (yaml.safe_load(text) or {})["questions"]
        found = [CodingQuestion.model_validate(entry) for entry in entries]
    except (yaml.YAMLError, KeyError, TypeError, ValidationError) as exc:
        raise ContentError(f"{CODING_FILE}: {exc}") from exc

    ids = [question.id for question in found]
    if len(set(ids)) != len(ids):
        raise ContentError(f"{CODING_FILE}: question ids must be unique")
    return found


@lru_cache
def _from_disk() -> list[CodingQuestion]:
    path = _locate(CODING_FILE)
    return parse(path.read_text(encoding="utf-8")) if path is not None else []


async def _download(settings: Settings) -> str:
    base = settings.supabase_url.rstrip("/")
    key = settings.supabase_secret_key
    async with httpx.AsyncClient(timeout=FETCH_TIMEOUT) as client:
        response = await client.get(
            f"{base}/storage/v1/object/authenticated/{settings.coding_seeds_path}",
            headers={"apikey": key, "Authorization": f"Bearer {key}"},
        )
    response.raise_for_status()
    return response.text


_downloaded: list[CodingQuestion] | None = None
_checked_at = float("-inf")


async def questions() -> list[CodingQuestion]:
    """The reviewed questions.

    When they live in Supabase Storage they are fetched again every few minutes,
    so editing them needs no deploy. A broken edit keeps the last good copy.
    """
    global _downloaded, _checked_at

    settings = get_settings()
    if settings.can_fetch_coding_seeds and time.monotonic() - _checked_at > REFRESH_SECONDS:
        _checked_at = time.monotonic()
        try:
            _downloaded = parse(await _download(settings))
        except (httpx.HTTPError, ContentError):
            log.exception("could not refresh the coding questions")

    if _downloaded is not None:
        found = _downloaded
    else:
        try:
            found = _from_disk()
        except ContentError:
            log.exception("could not read the coding questions")
            found = []
    return [question for question in found if question.reviewed]


def _pools(found: list[CodingQuestion], level: str) -> list[tuple[list[CodingQuestion], int]]:
    return [
        ([item for item in found if item.level == level and item.type == kind], count)
        for kind, count in ROUND_PLAN
    ]


async def levels() -> list[str]:
    """Levels with enough reviewed questions for a whole round."""
    found = await questions()
    return [
        level
        for level in DIFFICULTY_ORDER
        if all(len(pool) >= count for pool, count in _pools(found, level))
    ]


async def plan_round(level: str, seen: set[str]) -> list[CodingQuestion]:
    """Picks a round's questions, taking ones the user has not had before first."""
    if level not in await levels():
        raise CodingUnavailable(f"there are no coding rounds for {level or 'this level'} yet")

    picked: list[CodingQuestion] = []
    for pool, count in _pools(await questions(), level):
        random.shuffle(pool)
        pool.sort(key=lambda question: question.id in seen)
        picked += pool[:count]
    return picked
