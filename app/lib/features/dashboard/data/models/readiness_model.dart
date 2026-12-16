import '../../../sessions/domain/entities/session_round.dart';
import '../../domain/entities/readiness.dart';
import '../../domain/entities/user_summary.dart';

abstract final class ReadinessModel {
  static Readiness fromJson(Map<String, dynamic> json) {
    final overall = json['overall'] as Map<String, dynamic>;
    final weakest = json['weakest_topic'] as Map<String, dynamic>?;

    return Readiness(
      level: _level(json['level']),
      stage: switch (json['state']) {
        'partial' => ReadinessStage.partial,
        'estimate' => ReadinessStage.estimate,
        'final' => ReadinessStage.verdict,
        _ => ReadinessStage.notStarted,
      },
      score: overall['score'] as int?,
      band: _band(overall['band']),
      theory: _side(json['theory'] as Map<String, dynamic>),
      coding: _side(json['coding'] as Map<String, dynamic>),
      totalSessions: json['total_sessions'] as int,
      sessionsToVerdict: json['sessions_to_final'] as int,
      nextStep: _nextStep(json['next_step'] as Map<String, dynamic>),
      weakestTopic: weakest?['name'] as String?,
      topics: [
        for (final item in json['topics'] as List<dynamic>)
          _topic(item as Map<String, dynamic>),
      ],
      recent: [
        for (final item in json['recent_sessions'] as List<dynamic>)
          _session(item as Map<String, dynamic>),
      ],
      codingOffered: json['coding_offered'] as bool,
      rules: _rules(json),
    );
  }

  static Level _level(Object? value) => Level.values.firstWhere(
    (level) => level.name == value,
    orElse: () => Level.fallback,
  );

  static ReadinessBand? _band(Object? value) => switch (value) {
    'needs_work' => ReadinessBand.needsWork,
    'developing' => ReadinessBand.developing,
    'interview_ready' => ReadinessBand.interviewReady,
    _ => null,
  };

  static SideScore _side(Map<String, dynamic> json) => SideScore(
    score: json['score'] as int?,
    band: _band(json['band']),
    count: json['count'] as int,
    lastScore: json['last_score'] as int?,
    lastAt: DateTime.tryParse(json['last_at'] as String? ?? '')?.toLocal(),
  );

  static NextStep _nextStep(Map<String, dynamic> json) => NextStep(
    kind: switch (json['kind']) {
      'coding' => NextStepKind.coding,
      'practise_topic' => NextStepKind.practiseTopic,
      _ => NextStepKind.theory,
    },
    topicId: json['topic_id'] as String?,
    topicName: json['topic_name'] as String?,
  );

  static ReadinessTopic _topic(Map<String, dynamic> json) => ReadinessTopic(
    id: json['id'] as String,
    name: json['name'] as String,
    lastScore: json['last_score'] as int?,
  );

  static RecentSession _session(Map<String, dynamic> json) => RecentSession(
    id: json['id'] as String,
    round: json['round'] == SessionRound.coding.name
        ? SessionRound.coding
        : SessionRound.interview,
    title: json['title'] as String,
    level: _level(json['level']),
    score: json['score'] as int,
    questionCount: json['question_count'] as int,
    completedAt: DateTime.parse(json['completed_at'] as String).toLocal(),
  );

  static ScoringRules _rules(Map<String, dynamic> json) {
    final weights = json['weights'] as Map<String, dynamic>;
    final bands = json['bands'] as Map<String, dynamic>;

    return ScoringRules(
      theoryWeight: (weights['theory'] as num).toDouble(),
      codingWeight: (weights['coding'] as num).toDouble(),
      window: json['window'] as int,
      verdictSessions: json['final_min_sessions'] as int,
      developingMin: bands['developing'] as int,
      readyMin: bands['interview_ready'] as int,
    );
  }
}
