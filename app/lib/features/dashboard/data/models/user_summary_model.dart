import '../../../coding/domain/entities/coding_review.dart';
import '../../domain/entities/user_summary.dart';

abstract final class UserSummaryModel {
  static UserSummary fromJson(Map<String, dynamic> json) {
    return UserSummary(
      firstName: json['first_name'] as String? ?? '',
      plan: _plan(json['plan'] as String?),
      freeTotal: json['free_total'] as int? ?? 0,
      freeRemaining: json['free_remaining'] as int? ?? 0,
      bonusCredits: json['bonus_credits'] as int? ?? 0,
      completedInterviews: json['completed_interviews'] as int? ?? 0,
      interviewCount:
          json['interview_count'] as int? ??
          json['completed_interviews'] as int? ??
          0,
      readiness: json['readiness'] as int?,
      readinessBand: _band(json['readiness_band'] as String?),
      theoryScore: json['theory_score'] as int?,
      codingScore: json['coding_score'] as int?,
      theory: _stats(json['theory'], json['interview_count']),
      coding: _stats(json['coding']),
      codingSkills: _skills(json['coding_skills']),
      codingLevels: [
        for (final id in json['coding_levels'] as List<dynamic>? ?? const [])
          for (final level in Level.values)
            if (level.id == id) level,
      ],
      topics: [
        for (final item in json['topics'] as List<dynamic>? ?? const [])
          _topic(item as Map<String, dynamic>),
      ],
      recent: [
        for (final item in json['recent'] as List<dynamic>? ?? const [])
          _interview(item as Map<String, dynamic>),
      ],
      next: json['next'] == null
          ? null
          : _recommendation(json['next'] as Map<String, dynamic>),
      progress: json['progress'] == null
          ? null
          : _progress(json['progress'] as Map<String, dynamic>),
      proPrice: json['pro_price'] as String?,
      nextFreeInterviewAt: DateTime.tryParse(
        json['next_free_interview_at'] as String? ?? '',
      )?.toLocal(),
      referralAvailable: json['referral_available'] as bool? ?? false,
      firstInterviewFree: json['first_interview_free'] as bool? ?? false,
    );
  }

  // An older server only counts interviews.
  static RoundStats _stats(Object? json, [Object? count]) => switch (json) {
    final Map<String, dynamic> json => RoundStats(
      scored: json['scored'] as int? ?? 0,
      skipped: json['skipped'] as int? ?? 0,
      change: json['change'] as int?,
    ),
    _ => RoundStats(scored: count is int ? count : 0),
  };

  static Map<CodingSkill, double> _skills(Object? json) {
    if (json is! Map) return const {};

    const keys = {
      CodingSkill.correctness: 'correctness',
      CodingSkill.edgeCases: 'edge_cases',
      CodingSkill.readability: 'readability',
      CodingSkill.flutterIdioms: 'flutter_idioms',
    };
    return {
      for (final MapEntry(key: skill, value: name) in keys.entries)
        if (json[name] case final num score) skill: score.toDouble(),
    };
  }

  static Plan _plan(String? value) => value == 'pro' ? Plan.pro : Plan.free;

  static ReadinessBand? _band(String? value) => switch (value) {
    'needsWork' => ReadinessBand.needsWork,
    'developing' => ReadinessBand.developing,
    'interviewReady' => ReadinessBand.interviewReady,
    _ => null,
  };

  static TopicStatus _status(String? value) => switch (value) {
    'needsWork' => TopicStatus.needsWork,
    'developing' => TopicStatus.developing,
    'strong' => TopicStatus.strong,
    _ => TopicStatus.notTried,
  };

  static TopicProgress _topic(Map<String, dynamic> json) {
    return TopicProgress(
      id: json['id'] as String,
      name: json['name'] as String,
      covers: json['covers'] as String? ?? '',
      level: Level.fromId(json['difficulty'] as String? ?? ''),
      status: _status(json['status'] as String?),
      score: json['score'] as int?,
    );
  }

  static InterviewSummary _interview(Map<String, dynamic> json) {
    final date = json['date'] as String?;
    return InterviewSummary(
      sessionId: json['session_id'] as String,
      title: json['title'] as String? ?? '',
      questions: json['questions'] as int? ?? 0,
      date: date == null ? null : DateTime.tryParse(date)?.toLocal(),
      score: json['score'] as int?,
    );
  }

  static ProgressSummary _progress(Map<String, dynamic> json) {
    return ProgressSummary(
      firstScore: json['first_score'] as int? ?? 0,
      latestScore: json['latest_score'] as int? ?? 0,
      strongest: json['strongest'] as String? ?? '',
      mostImproved: json['most_improved'] as String? ?? '',
      practiseNext: json['practise_next'] as String? ?? '',
    );
  }

  static Recommendation _recommendation(Map<String, dynamic> json) {
    return Recommendation(
      topicId: json['topic_id'] as String,
      topicName: json['topic_name'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      level: Level.fromId(json['difficulty'] as String? ?? ''),
      questionCount: json['question_count'] as int? ?? 3,
      minutes: json['minutes'] as int? ?? 0,
    );
  }
}
