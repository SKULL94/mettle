import '../../../coding/domain/entities/coding_review.dart';
import 'question.dart';
import 'turn_score.dart';

class InterviewTurn {
  const InterviewTurn({
    required this.question,
    this.answer,
    this.score,
    this.review,
  });

  final Question question;
  final String? answer;
  final TurnScore? score;

  /// Set in coding rounds, which are not given a [score].
  final CodingReview? review;

  bool get isAnswered => answer != null;

  InterviewTurn withAnswer(String value) => InterviewTurn(
    question: question,
    answer: value,
    score: score,
    review: review,
  );

  InterviewTurn withScore(TurnScore value) => InterviewTurn(
    question: question,
    answer: answer,
    score: value,
    review: review,
  );
}
