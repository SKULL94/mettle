import 'key_point_result.dart';

class TurnScore {
  const TurnScore({
    required this.correctness,
    required this.depth,
    required this.clarity,
    required this.structure,
    this.missing = const <String>[],
    this.keyPoints = const <KeyPointResult>[],
    this.strongAnswer = '',
  });

  final int correctness;
  final int depth;
  final int clarity;
  final int structure;
  final List<String> missing;

  /// The answer key checklist; empty when the question had no key.
  final List<KeyPointResult> keyPoints;

  /// A model answer, shown on the scorecard only; empty when there is none.
  final String strongAnswer;

  int get coveredCount =>
      keyPoints.where((p) => p.status == KeyPointStatus.covered).length;

  int get overall {
    const dimensions = 4;
    const maxPerDimension = 5;
    final total = correctness + depth + clarity + structure;
    return (total / (dimensions * maxPerDimension) * 100).round();
  }

  int get weakest =>
      [correctness, depth, clarity, structure].reduce((a, b) => a < b ? a : b);
}
