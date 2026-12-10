import '../../../sessions/domain/entities/session_round.dart';
import 'difficulty.dart';
import 'interview_topic.dart';

class SessionConfig {
  const SessionConfig({
    required this.topic,
    required this.questionCount,
    this.difficulty,
    this.round = SessionRound.interview,
  });

  /// Free sessions are always 3 questions; longer ones come with Pro.
  static const allowedQuestionCounts = <int>[3];
  static const estimatedMinutes = <int, int>{3: 10, 5: 18, 10: 35};
  static const defaultQuestionCount = 3;

  final InterviewTopic topic;
  final int questionCount;
  final Difficulty? difficulty;
  final SessionRound round;
}
