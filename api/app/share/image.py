import io
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from ..config import API_DIR
from .content import ScoreCard, out_of_five, questions_label

# The Open Graph size LinkedIn and others expect for a large preview.
WIDTH = 1200
HEIGHT = 630

BG_BASE = (14, 14, 17)
BG_GLOW = (28, 26, 39)
PANEL_FILL = "#17171C"
PANEL_BORDER = "#2A2A31"
TRACK = "#2E2E38"
TEXT_PRIMARY = "#F4F4F5"
TEXT_SECONDARY = "#B4B4BD"
TEXT_TERTIARY = "#8E8E98"

SCORE_WEAK = "#F87171"
SCORE_DEVELOPING = "#FB923C"
SCORE_SOLID = "#FBBF24"
SCORE_STRONG = "#34D399"

ASSETS = API_DIR / "assets"
SANS = ASSETS / "fonts" / "Inter-Variable.ttf"
MONO = ASSETS / "fonts" / "JetBrainsMono-Variable.ttf"
ICON = ASSETS / "mettle-icon.png"
DEFAULT_IMAGE = ASSETS / "og-default.png"

LEFT = 90
TEXT_RIGHT = 700
ICON_SIZE = 72
TOPIC_TOP = 250
TOPIC_SIZES = (56, 50, 44, 40)
TOPIC_MAX_LINES = 2
PANEL = (762, 150, 1110, 480)
PANEL_PADDING = 30
ROW_GAP = 62
BAR_HEIGHT = 8


@lru_cache(maxsize=32)
def font(path: Path, size: int, weight: str) -> ImageFont.FreeTypeFont:
    loaded = ImageFont.truetype(str(path), size)
    loaded.set_variation_by_name(weight)
    return loaded


def text_width(text: str, face: ImageFont.FreeTypeFont) -> float:
    return face.getlength(text)


def score_color(percent: int) -> str:
    if percent < 40:
        return SCORE_WEAK
    if percent < 60:
        return SCORE_DEVELOPING
    if percent < 80:
        return SCORE_SOLID
    return SCORE_STRONG


def wrap(text: str, face: ImageFont.FreeTypeFont, max_width: int) -> list[str]:
    lines: list[str] = []
    current = ""
    for word in text.split():
        candidate = f"{current} {word}".strip()
        if text_width(candidate, face) <= max_width or not current:
            current = candidate
        else:
            lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def shorten(line: str, face: ImageFont.FreeTypeFont, max_width: int) -> str:
    if text_width(line, face) <= max_width:
        return line
    while line and text_width(f"{line}…", face) > max_width:
        line = line[:-1]
    return f"{line.rstrip()}…"


def fit_topic(text: str, max_width: int) -> tuple[ImageFont.FreeTypeFont, list[str]]:
    """The largest size that fits the topic in two lines, else the smallest, cut short."""
    for size in TOPIC_SIZES:
        face = font(SANS, size, "Bold")
        lines = wrap(text, face, max_width)
        if len(lines) <= TOPIC_MAX_LINES and all(
            text_width(line, face) <= max_width for line in lines
        ):
            return face, lines

    face = font(SANS, TOPIC_SIZES[-1], "Bold")
    lines = wrap(text, face, max_width)
    kept = lines[:TOPIC_MAX_LINES]
    if len(lines) > TOPIC_MAX_LINES:
        kept[-1] = f"{kept[-1]} {' '.join(lines[TOPIC_MAX_LINES:])}"
    return face, [shorten(line, face, max_width) for line in kept]


def background() -> Image.Image:
    image = Image.new("RGB", (WIDTH, HEIGHT), BG_BASE)
    glow = Image.radial_gradient("L").resize((WIDTH * 2, WIDTH * 2))
    mask = glow.point(lambda value: 255 - value).crop((0, WIDTH, WIDTH, WIDTH + HEIGHT))
    image.paste(Image.new("RGB", (WIDTH, HEIGHT), BG_GLOW), (0, 0), mask)
    return image


@lru_cache(maxsize=1)
def icon() -> Image.Image:
    size = (ICON_SIZE, ICON_SIZE)
    return Image.open(ICON).convert("RGBA").resize(size, Image.Resampling.LANCZOS)


def draw_brand(image: Image.Image, draw: ImageDraw.ImageDraw) -> None:
    top = 80
    image.paste(icon(), (LEFT, top), icon())
    draw.text(
        (LEFT + ICON_SIZE + 20, top + ICON_SIZE / 2),
        "Mettle",
        font=font(SANS, 40, "Bold"),
        fill=TEXT_PRIMARY,
        anchor="lm",
    )


def draw_panel(draw: ImageDraw.ImageDraw, card: ScoreCard) -> None:
    draw.rounded_rectangle(PANEL, radius=16, fill=PANEL_FILL, outline=PANEL_BORDER, width=1)
    left = PANEL[0] + PANEL_PADDING
    right = PANEL[2] - PANEL_PADDING
    draw.text(
        (left, PANEL[1] + 40),
        "SCORECARD",
        font=font(SANS, 16, "Medium"),
        fill=TEXT_TERTIARY,
        anchor="lm",
    )

    label_face = font(SANS, 22, "Regular")
    value_face = font(MONO, 20, "Bold")
    y = PANEL[1] + 89
    for label, score in card.scores:
        value = max(0, min(score, 5))
        draw.text((left, y), label, font=label_face, fill=TEXT_SECONDARY, anchor="lm")
        draw.text((right, y), f"{value}/5", font=value_face, fill=TEXT_PRIMARY, anchor="rm")
        bar_top = y + 23
        draw.rounded_rectangle(
            (left, bar_top, right, bar_top + BAR_HEIGHT), radius=4, fill=TRACK
        )
        if value:
            filled = left + (right - left) * value / 5
            draw.rounded_rectangle(
                (left, bar_top, filled, bar_top + BAR_HEIGHT),
                radius=4,
                fill=score_color(value * 20),
            )
        y += ROW_GAP


def draw_summary(draw: ImageDraw.ImageDraw, card: ScoreCard) -> None:
    parts = (card.kind.upper(), card.level.upper(), questions_label(card.questions).upper())
    overline = "  ·  ".join(parts)
    draw.text(
        (LEFT, TOPIC_TOP - 40),
        overline,
        font=font(SANS, 20, "SemiBold"),
        fill=TEXT_TERTIARY,
    )

    face, lines = fit_topic(card.topic, TEXT_RIGHT - LEFT)
    y = float(TOPIC_TOP)
    for line in lines:
        draw.text((LEFT, y), line, font=face, fill=TEXT_PRIMARY)
        y += face.size + 10

    baseline = y + 120
    score = out_of_five(card.overall)
    score_face = font(SANS, 112, "Bold")
    draw.text(
        (LEFT, baseline), score, font=score_face, fill=score_color(card.overall), anchor="ls"
    )
    draw.text(
        (LEFT + text_width(score, score_face) + 16, baseline),
        "/ 5",
        font=font(SANS, 40, "Medium"),
        fill=TEXT_TERTIARY,
        anchor="ls",
    )


def png(image: Image.Image) -> bytes:
    buffer = io.BytesIO()
    image.save(buffer, format="PNG", optimize=True)
    return buffer.getvalue()


@lru_cache(maxsize=256)
def render_card(card: ScoreCard) -> bytes:
    image = background()
    draw = ImageDraw.Draw(image)
    draw_brand(image, draw)
    draw_summary(draw, card)
    draw_panel(draw, card)
    return png(image)


@lru_cache(maxsize=1)
def default_png() -> bytes:
    return DEFAULT_IMAGE.read_bytes()
