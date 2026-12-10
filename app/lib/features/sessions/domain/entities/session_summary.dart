import '../../../coding/domain/entities/coding_review.dart';
import '../../../interview/domain/entities/difficulty.dart';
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
    this.level,
    this.followUpCount = 0,
    this.bugCount = 0,
    this.codingScores,
    this.allSkipped = false,
  });

  final String id;
  final String topic;

  final int overallScore;
  final DateTime completedAt;
  final int questionCount;
  final int skippedCount;
  final SessionRound round;
  final Difficulty? level;

  /// Follow-ups the user answered.
  final int followUpCount;
  final int bugCount;
  final CodingScores? codingScores;

  /// Nothing was answered, so the score says nothing about the user.
  final bool allSkipped;

  bool get isCoding => round == SessionRound.coding;

  int get answeredCount => questionCount - skippedCount;
}
