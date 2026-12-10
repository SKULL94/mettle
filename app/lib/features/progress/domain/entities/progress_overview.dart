import '../../../coding/domain/entities/coding_review.dart';
import '../../../sessions/domain/entities/session_summary.dart';
import '../../../sessions/domain/entities/topic_mastery.dart';

class ProgressOverview {
  const ProgressOverview({
    required this.trend,
    required this.mastery,
    required this.history,
    this.codingTrend = const [],
    this.codingScores,
  });

  const ProgressOverview.empty()
    : trend = const [],
      mastery = const [],
      history = const [],
      codingTrend = const [],
      codingScores = null;

  final List<int> trend;
  final List<TopicMastery> mastery;
  final List<SessionSummary> history;
  final List<int> codingTrend;
  final CodingScores? codingScores;

  bool get isEmpty => history.isEmpty;
}
