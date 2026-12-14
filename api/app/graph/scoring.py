"""Answer-key scoring: correctness as a checklist, not a judgement.

When a question has key points, the grader marks each one covered, partial or
missed, and correctness is computed from that coverage instead of being scored
by the model. The other three dimensions are still the model's.
"""

import logging

from ..providers.base import KeyPointResult, Score

log = logging.getLogger("mettle.scoring")

MIN_SCORE = 1
MAX_SCORE = 5
PARTIAL_WEIGHT = 0.5
FACTUAL_ERROR_PENALTY = 1


def coverage(results: list[KeyPointResult]) -> float:
    if not results:
        return 0.0
    covered = sum(1 for item in results if item.status == "covered")
    partial = sum(1 for item in results if item.status == "partial")
    return (covered + PARTIAL_WEIGHT * partial) / len(results)


def correctness_from(results: list[KeyPointResult], has_factual_errors: bool) -> int:
    """Map coverage onto the rubric's 1-5 scale: none covered is 1, all is 5.

    One penalty for stating something wrong, however many errors there are.
    """
    value = MIN_SCORE + int((MAX_SCORE - MIN_SCORE) * coverage(results) + 0.5)
    if has_factual_errors:
        value -= FACTUAL_ERROR_PENALTY
    return max(MIN_SCORE, min(MAX_SCORE, value))


def matched(
    verdicts: list[KeyPointResult], points: list[str]
) -> list[KeyPointResult] | None:
    by_index = {item.index: item for item in verdicts}
    if len(verdicts) != len(points) or sorted(by_index) != list(range(len(points))):
        return None
    return [
        KeyPointResult(
            index=index,
            text=text,
            status=by_index[index].status,
            evidence=by_index[index].evidence if by_index[index].status != "missed" else "",
        )
        for index, text in enumerate(points)
    ]


def apply_answer_key[S: Score](score: S, points: list[str]) -> S:
    """Fold the grader's per-point verdicts into the score.

    Without key points, or when the grader's verdicts do not line up with them,
    the score is returned exactly as the model gave it (minus any stray
    verdicts), so grading never gets worse than it was without a key.
    """
    if not points:
        return score.model_copy(update={"key_points": [], "factual_errors": []})

    results = matched(score.key_points, points)
    if results is None:
        log.warning(
            "grader returned %s key-point verdicts for %s points; using its correctness",
            len(score.key_points),
            len(points),
        )
        return score.model_copy(update={"key_points": []})

    return score.model_copy(
        update={
            "key_points": results,
            "correctness": correctness_from(results, bool(score.factual_errors)),
            "missing": [item.text for item in results if item.status != "covered"],
        }
    )


def unanswered(points: list[str]) -> list[KeyPointResult]:
    return [
        KeyPointResult(index=index, text=text, status="missed") for index, text in enumerate(points)
    ]
