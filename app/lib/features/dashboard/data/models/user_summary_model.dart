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
      unfinishedSessions: json['unfinished_sessions'] as int? ?? 0,
      interviewCount:
          json['interview_count'] as int? ??
          json['completed_interviews'] as int? ??
          0,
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

  static TopicProgress _topic(Map<String, dynamic> json) {
    return TopicProgress(
      id: json['id'] as String,
      name: json['name'] as String,
      covers: json['covers'] as String? ?? '',
      level: Level.fromId(json['difficulty'] as String? ?? ''),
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
}
