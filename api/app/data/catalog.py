from functools import lru_cache
from pathlib import Path
from typing import Any

import yaml
from pydantic import BaseModel, Field

DATA_DIR = Path(__file__).resolve().parent
SECRETS_DIR = Path("/etc/secrets")
TOPICS_PATH = DATA_DIR / "topics.yaml"
BANK_FILE = "question_bank.yaml"
SEEDS_FILE = "question_seeds.yaml"

DIFFICULTY_ORDER = ("easy", "medium", "hard")
MIXED_TOPIC = "mixed"


MIN_KEY_POINTS = 2
MAX_KEY_POINTS = 6


class Seed(BaseModel):
    scenario: str
    question: str = ""
    probes: str = ""
    must_cover: list[str] = Field(default_factory=list)
    strong_answer: str = ""


class BankQuestion(BaseModel):
    """A question asked word for word, with its answer key when it has one.

    `key_points` are the ideas a complete answer reaches; the grader checks the
    answer against them. Both they and `strong_answer` are only shown on the
    scorecard, after the candidate has answered.
    """

    text: str
    key_points: list[str] = Field(default_factory=list)
    strong_answer: str = ""


class ContentError(ValueError):
    pass


class Topic(BaseModel):
    id: str
    label: str
    covers: str
    difficulty: str = ""
    questions: list[BankQuestion] = Field(default_factory=list)
    seeds: list[Seed] = Field(default_factory=list)


class Difficulty(BaseModel):
    id: str
    label: str
    seniority: str
    brief: str
    topics: list[Topic] = Field(default_factory=list)


class UnknownTopic(Exception):
    pass


def _locate(name: str) -> Path | None:
    for folder in (DATA_DIR, SECRETS_DIR):
        candidate = folder / name
        if candidate.is_file():
            return candidate
    return None


def _load(name: str) -> dict[str, Any]:
    path = _locate(name)
    if path is None:
        return {}
    return yaml.safe_load(path.read_text(encoding="utf-8")) or {}


def _tidy(value: str) -> str:
    return " ".join(value.split())


def _key_points(where: str, raw: Any) -> list[str]:
    points = [_tidy(str(point)) for point in raw or []]
    if points and not MIN_KEY_POINTS <= len(points) <= MAX_KEY_POINTS:
        raise ContentError(
            f"{where}: needs {MIN_KEY_POINTS}-{MAX_KEY_POINTS} key points, has {len(points)}"
        )
    return points


def _bank_question(topic_id: str, entry: Any) -> BankQuestion:
    if isinstance(entry, str):
        return BankQuestion(text=_tidy(entry))

    if not isinstance(entry, dict) or not entry.get("question"):
        raise ContentError(f"{BANK_FILE} [{topic_id}]: an entry needs a 'question'")

    text = _tidy(entry["question"])
    # A drafted key that the developer has not reviewed yet is kept in the file
    # but never used: an unchecked key point would grade answers wrongly.
    if not entry.get("reviewed", True):
        return BankQuestion(text=text)

    return BankQuestion(
        text=text,
        key_points=_key_points(f"{BANK_FILE} [{topic_id}] {text[:40]!r}", entry.get("must_cover")),
        strong_answer=str(entry.get("strong_answer") or "").strip(),
    )


@lru_cache
def _bank() -> dict[str, list[BankQuestion]]:
    raw = _load(BANK_FILE)
    return {
        topic_id: [_bank_question(topic_id, entry) for entry in entries]
        for topic_id, entries in raw.items()
    }


@lru_cache
def _seeds() -> dict[str, list[Seed]]:
    raw = _load(SEEDS_FILE)
    return {
        topic_id: [
            Seed(
                scenario=_tidy(entry["scenario"]),
                question=_tidy(entry.get("question") or ""),
                probes=_tidy(entry.get("probes", "")),
                must_cover=_key_points(f"{SEEDS_FILE} [{topic_id}]", entry.get("must_cover")),
                strong_answer=str(entry.get("strong_answer") or "").strip(),
            )
            for entry in entries
        ]
        for topic_id, entries in raw.items()
    }


@lru_cache
def catalog() -> list[Difficulty]:
    raw = yaml.safe_load(TOPICS_PATH.read_text(encoding="utf-8"))
    bank = _bank()
    seeds = _seeds()

    levels: list[Difficulty] = []
    for key in DIFFICULTY_ORDER:
        entry = raw[key]
        topics = [
            Topic(
                id=item["id"],
                label=item["label"],
                covers=_tidy(item["covers"]),
                difficulty=key,
                questions=bank.get(item["id"], []),
                seeds=seeds.get(item["id"], []),
            )
            for item in entry["topics"]
        ]
        levels.append(
            Difficulty(
                id=key,
                label=entry["label"],
                seniority=entry["seniority"],
                brief=" ".join(entry["brief"].split()),
                topics=topics,
            )
        )
    return levels


@lru_cache
def _by_topic_id() -> dict[str, tuple[Difficulty, Topic]]:
    return {topic.id: (level, topic) for level in catalog() for topic in level.topics}


def resolve(topic_id: str) -> tuple[Difficulty, Topic]:
    found = _by_topic_id().get(topic_id)
    if found is None:
        raise UnknownTopic(topic_id)
    return found


def topic_ids_for_level(level_id: str) -> list[str]:
    for level in catalog():
        if level.id == level_id:
            return [topic.id for topic in level.topics]
    raise UnknownTopic(level_id)


def topic_ids() -> list[str]:
    return list(_by_topic_id())


def content_counts() -> dict[str, int]:
    topics = [topic for level in catalog() for topic in level.topics]
    return {
        "topics": len(topics),
        "questions": sum(len(topic.questions) for topic in topics),
        "seeds": sum(len(topic.seeds) for topic in topics),
        "answer_keys": sum(
            1 for topic in topics for question in topic.questions if question.key_points
        ),
    }


def content_sources() -> dict[str, str]:
    return {
        name: str(path) if (path := _locate(name)) else "missing"
        for name in (BANK_FILE, SEEDS_FILE)
    }
