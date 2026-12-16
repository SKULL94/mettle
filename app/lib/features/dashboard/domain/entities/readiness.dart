import '../../../sessions/domain/entities/session_round.dart';
import 'user_summary.dart';

/// How much of the overall score a user has unlocked.
enum ReadinessStage { notStarted, partial, estimate, verdict }

enum NextStepKind { theory, coding, practiseTopic }

class NextStep {
  const NextStep({required this.kind, this.topicId, this.topicName});

  final NextStepKind kind;
  final String? topicId;
  final String? topicName;
}

/// A theory or coding score, averaged over the latest sessions.
class SideScore {
  const SideScore({
    this.score,
    this.band,
    this.count = 0,
    this.lastScore,
    this.lastAt,
  });

  final int? score;
  final ReadinessBand? band;
  final int count;
  final int? lastScore;
  final DateTime? lastAt;
}

class ReadinessTopic {
  const ReadinessTopic({required this.id, required this.name, this.lastScore});

  final String id;
  final String name;
  final int? lastScore;
}

class RecentSession {
  const RecentSession({
    required this.id,
    required this.round,
    required this.title,
    required this.level,
    required this.score,
    required this.questionCount,
    required this.completedAt,
  });

  final String id;
  final SessionRound round;
  final String title;
  final Level level;
  final int score;
  final int questionCount;
  final DateTime completedAt;
}

/// The scoring settings the server used, so the app can explain them.
class ScoringRules {
  const ScoringRules({
    this.theoryWeight = 0.5,
    this.codingWeight = 0.5,
    this.window = 3,
    this.verdictSessions = 3,
    this.developingMin = 40,
    this.readyMin = 70,
  });

  final double theoryWeight;
  final double codingWeight;
  final int window;
  final int verdictSessions;
  final int developingMin;
  final int readyMin;

  bool get countsEqually => theoryWeight == codingWeight;

  ReadinessBand bandOf(int score) {
    if (score < developingMin) return ReadinessBand.needsWork;
    if (score < readyMin) return ReadinessBand.developing;
    return ReadinessBand.interviewReady;
  }
}

class Readiness {
  const Readiness({
    required this.level,
    required this.stage,
    required this.theory,
    required this.coding,
    required this.totalSessions,
    required this.sessionsToVerdict,
    required this.nextStep,
    required this.topics,
    required this.recent,
    required this.codingOffered,
    this.score,
    this.band,
    this.weakestTopic,
    this.rules = const ScoringRules(),
  });

  final Level level;
  final ReadinessStage stage;
  final int? score;
  final ReadinessBand? band;
  final SideScore theory;
  final SideScore coding;
  final int totalSessions;
  final int sessionsToVerdict;
  final NextStep nextStep;
  final String? weakestTopic;
  final List<ReadinessTopic> topics;

  /// The newest sessions at any level.
  final List<RecentSession> recent;

  /// False while this level has too few coding questions for a round.
  final bool codingOffered;
  final ScoringRules rules;

  /// What to practise next in theory, even when coding is the next step.
  ReadinessTopic? get recommendedTopic {
    if (topics.isEmpty) return null;
    return topics.where((topic) => topic.id == nextStep.topicId).firstOrNull ??
        topics.where((topic) => topic.lastScore == null).firstOrNull ??
        topics.reduce((a, b) => b.lastScore! < a.lastScore! ? b : a);
  }
}
