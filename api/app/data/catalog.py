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


class Seed(BaseModel):
    scenario: str
    probes: str = ""
    must_cover: list[str] = Field(default_factory=list)


class Topic(BaseModel):
    id: str
    label: str
    covers: str
    difficulty: str = ""
    questions: list[str] = Field(default_factory=list)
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


@lru_cache
def _bank() -> dict[str, list[str]]:
    raw = _load(BANK_FILE)
    return {
        topic_id: [" ".join(question.split()) for question in questions]
        for topic_id, questions in raw.items()
    }


def _tidy(value: str) -> str:
    return " ".join(value.split())


@lru_cache
def _seeds() -> dict[str, list[Seed]]:
    raw = _load(SEEDS_FILE)
    return {
        topic_id: [
            Seed(
                scenario=_tidy(entry["scenario"]),
                probes=_tidy(entry.get("probes", "")),
                must_cover=[_tidy(point) for point in entry.get("must_cover", [])],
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
    return {
        topic.id: (level, topic) for level in catalog() for topic in level.topics
    }


def resolve(topic_id: str) -> tuple[Difficulty, Topic]:
    found = _by_topic_id().get(topic_id)
    if found is None:
        raise UnknownTopic(topic_id)
    return found


def topic_ids() -> list[str]:
    return list(_by_topic_id())


def content_counts() -> dict[str, int]:
    topics = [topic for level in catalog() for topic in level.topics]
    return {
        "topics": len(topics),
        "questions": sum(len(topic.questions) for topic in topics),
        "seeds": sum(len(topic.seeds) for topic in topics),
    }


def content_sources() -> dict[str, str]:
    return {
        name: str(path) if (path := _locate(name)) else "missing"
        for name in (BANK_FILE, SEEDS_FILE)
    }
