import html
import json
from dataclasses import dataclass

from ..graph.state import Round

DIMENSION_LABELS = (
    ("correctness", "Correctness"),
    ("depth", "Depth"),
    ("clarity", "Clarity"),
    ("structure", "Structure"),
    ("edge_cases", "Edge cases"),
    ("readability", "Readability"),
    ("flutter_idioms", "Flutter idioms"),
)

GENERIC_TITLE = "Mettle · How interview-ready are you?"
GENERIC_DESCRIPTION = (
    "Real Flutter interview questions and a coding round. Get a readiness score "
    "and feedback on every answer."
)
INVITE_TITLE = "How interview-ready are you?"
TAGLINE = "Practise real Flutter interview questions on Mettle."


@dataclass(frozen=True)
class ScoreCard:
    share_id: str
    topic: str
    level: str
    overall: int
    dimensions: tuple[tuple[str, int], ...]
    questions: int
    round: Round = "interview"

    @property
    def kind(self) -> str:
        return "coding round" if self.round == "coding" else "mock interview"

    @property
    def scores(self) -> list[tuple[str, int]]:
        """Each score with the name to show for it."""
        labels = dict(DIMENSION_LABELS)
        return [(labels[name], value) for name, value in self.dimensions]


def out_of_five(overall: int) -> str:
    return f"{max(0, min(overall, 100)) / 20:.1f}"


def questions_label(count: int) -> str:
    return f"{count} question" if count == 1 else f"{count} questions"


def dimensions_line(card: ScoreCard) -> str:
    return " · ".join(f"{label} {value}/5" for label, value in card.scores)


def title(card: ScoreCard) -> str:
    return f"Scored {out_of_five(card.overall)}/5 · {card.topic}"


def description(card: ScoreCard) -> str:
    return (
        f"{card.level} {card.kind}, {questions_label(card.questions)}. "
        "Practise real Flutter interview questions on Mettle."
    )


def share_text(card: ScoreCard | None) -> str:
    if card is None:
        return (
            "I'm checking my Flutter interview readiness on Mettle. Real questions, "
            "scored answers, detailed feedback. How interview-ready are you? 👉"
        )
    return (
        f"Just scored {out_of_five(card.overall)}/5 on {card.topic} ({card.level}) "
        f"in a {card.kind} on Mettle. Practising with real Flutter interview questions 👉"
    )


def caption(card: ScoreCard | None, url: str) -> str:
    return f"{share_text(card)} {url}"


def share_url(base: str, share_id: str) -> str:
    return f"{base}/s/{share_id}"


def image_url(base: str, share_id: str) -> str:
    return f"{base}/s/{share_id}/og.png"


def app_url(app_base: str, share_id: str | None) -> str:
    if share_id is None:
        return f"{app_base}/"
    return f"{app_base}/?ref={share_id}"


@dataclass(frozen=True)
class PageTags:
    title: str
    description: str
    url: str
    image: str
    app_url: str


def page_html(tags: PageTags) -> str:
    title_text = html.escape(tags.title)
    description_text = html.escape(tags.description)
    url = html.escape(tags.url)
    image = html.escape(tags.image)
    app_link = html.escape(tags.app_url)
    redirect = json.dumps(tags.app_url).replace("<", "\\u003c").replace(">", "\\u003e")
    return f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{title_text}</title>
  <meta name="description" content="{description_text}">
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="Mettle">
  <meta property="og:title" content="{title_text}">
  <meta property="og:description" content="{description_text}">
  <meta property="og:url" content="{url}">
  <meta property="og:image" content="{image}">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="{title_text}">
  <meta name="twitter:description" content="{description_text}">
  <meta name="twitter:image" content="{image}">
  <link rel="canonical" href="{url}">
</head>
<body>
  <p><a href="{app_link}">Continue to Mettle →</a></p>
  <script>location.replace({redirect});</script>
</body>
</html>
"""
