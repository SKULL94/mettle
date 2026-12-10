import '../../../interview/domain/entities/key_point_result.dart';

enum CommentKind { good, missed, syntax }

typedef LineComment = ({int line, CommentKind kind, String text});

class CodingScores {
  const CodingScores({
    required this.correctness,
    required this.edgeCases,
    required this.readability,
    required this.flutterIdioms,
  });

  /// The mean of several rounds, or null when there are none.
  static CodingScores? averageOf(List<CodingScores> rounds) {
    if (rounds.isEmpty) return null;

    int mean(int Function(CodingScores) score) =>
        (rounds.map(score).reduce((a, b) => a + b) / rounds.length).round();

    return CodingScores(
      correctness: mean((round) => round.correctness),
      edgeCases: mean((round) => round.edgeCases),
      readability: mean((round) => round.readability),
      flutterIdioms: mean((round) => round.flutterIdioms),
    );
  }

  final int correctness;
  final int edgeCases;
  final int readability;
  final int flutterIdioms;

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
