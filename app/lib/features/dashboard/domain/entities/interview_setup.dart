import 'user_summary.dart';

const questionCounts = <int>[3, 5, 10];
const questionMinutes = <int, int>{3: 10, 5: 18, 10: 35};

/// Every free session is this long, whatever the level or topic. The API
/// enforces it too; longer sessions are part of Pro.
const freeQuestionCount = 3;

const quickCheckQuestions = 3;
const quickCheckMinutes = 10;

/// What the Brief page is about to start.
final class InterviewSetup {
  const InterviewSetup({
    this.mode = InterviewMode.quickCheck,
    this.level = Level.fallback,
    this.topicId,
    this.questionCount = freeQuestionCount,
  });

  final InterviewMode mode;
  final Level level;
  final String? topicId;
  final int questionCount;

  bool get isQuickCheck => mode == InterviewMode.quickCheck;

  int get effectiveCount => isQuickCheck || questionCount > freeQuestionCount
      ? freeQuestionCount
      : questionCount;

  int get minutes => questionMinutes[effectiveCount] ?? quickCheckMinutes;
}
