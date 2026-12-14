import '../../../interview/domain/entities/key_point_result.dart';

enum CommentKind { good, missed, syntax }

typedef LineComment = ({int line, CommentKind kind, String text});

enum CodingSkill { correctness, edgeCases, readability, flutterIdioms }

class CodingScores {
  const CodingScores({
    required this.correctness,
    required this.edgeCases,
    required this.readability,
    required this.flutterIdioms,
  });

  final int correctness;
  final int edgeCases;
  final int readability;
  final int flutterIdioms;

  int operator [](CodingSkill skill) => switch (skill) {
    CodingSkill.correctness => correctness,
    CodingSkill.edgeCases => edgeCases,
    CodingSkill.readability => readability,
    CodingSkill.flutterIdioms => flutterIdioms,
  };

  CodingSkill get weakest =>
      CodingSkill.values.reduce((a, b) => this[b] < this[a] ? b : a);

  double get average =>
      (correctness + edgeCases + readability + flutterIdioms) / 4;
}

/// What the scorecard shows for one question of a coding round.
class CodingReview {
  const CodingReview({
    this.scores,
    this.title = '',
    this.topic = '',
    this.isBug = false,
    this.starterCode = '',
    this.strongAnswer = '',
    this.explanation = '',
    this.summary = '',
    this.isCode = false,
    this.keyPoints = const [],
    this.comments = const [],
  });

  /// Null on follow-ups, which add to their question's scores instead.
  final CodingScores? scores;
  final String title;
  final String topic;
  final bool isBug;
  final String starterCode;
  final String strongAnswer;
  final String explanation;
  final String summary;

  /// Whether the answer was written as code or in words.
  final bool isCode;
  final List<KeyPointResult> keyPoints;
  final List<LineComment> comments;
}
