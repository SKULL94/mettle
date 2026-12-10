import '../../../sessions/domain/entities/session_summary.dart';

class ProgressOverview {
  const ProgressOverview({
    required this.trend,
    required this.history,
    this.codingTrend = const [],
  });

  const ProgressOverview.empty()
    : trend = const [],
      history = const [],
      codingTrend = const [];

  final List<int> trend;
  final List<SessionSummary> history;
  final List<int> codingTrend;

  bool get hasTheory => history.any((session) => !session.isCoding);

  bool get hasCoding => history.any((session) => session.isCoding);

  bool get isEmpty => history.isEmpty;
}
