import 'session_round.dart';

class SessionSummary {
  const SessionSummary({
    required this.id,
    required this.topic,
    required this.overallScore,
    required this.completedAt,
    required this.questionCount,
    this.skippedCount = 0,
    this.round = SessionRound.interview,
  });

  final String id;
  final String topic;

  final int overallScore;
  final DateTime completedAt;
  final int questionCount;
  final int skippedCount;
  final SessionRound round;

  bool get isCoding => round == SessionRound.coding;

  int get answeredCount => questionCount - skippedCount;
}
