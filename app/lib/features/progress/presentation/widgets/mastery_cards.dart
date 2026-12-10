import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/score_colors.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../coding/domain/entities/coding_review.dart';
import '../../../coding/presentation/widgets/skill_label.dart';
import '../../../interview/domain/entities/interview_topic.dart';
import '../../../interview/presentation/widgets/topic_label.dart';
import '../../../sessions/domain/entities/topic_mastery.dart';
import 'score_bar.dart';

class TopicMasteryCard extends StatelessWidget {
  const TopicMasteryCard({required this.mastery, super.key});

  /// Lowest first.
  final List<TopicMastery> mastery;

  @override
  Widget build(BuildContext context) {
    return _BarCard(
      title: AppStrings.theoryMastery,
      note: AppStrings.topicCount(mastery.length),
      bars: [
        for (final entry in mastery.reversed)
          ScoreBar(
            label: topicLabel(InterviewTopic.fromId(entry.topic)),
            value: '${entry.score}',
            fraction: entry.score / 100,
            color: context.colors.accent,
            semanticLabel: AppStrings.masterySemantics(
              topicLabel(InterviewTopic.fromId(entry.topic)),
              entry.score,
              ScoreColors.labelFor(entry.score),
            ),
          ),
      ],
      footer: mastery.isEmpty ? const Text(AppStrings.masteryEmpty) : null,
    );
  }
}

class CodingSkillsCard extends StatelessWidget {
  const CodingSkillsCard({
    required this.skills,
    required this.weakest,
    required this.rounds,
    super.key,
  });

  static const _top = 5;

  final Map<CodingSkill, double> skills;
  final CodingSkill weakest;
  final int rounds;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sorted =
        skills.entries.where((entry) => entry.key != weakest).toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return _BarCard(
      title: AppStrings.codingSkills,
      note: AppStrings.averageOfRounds(rounds),
      bars: [
        for (final MapEntry(key: skill, value: score)
            in <MapEntry<CodingSkill, double>>[
              ...sorted,
              MapEntry(weakest, skills[weakest] ?? 0),
            ])
          ScoreBar(
            label: skillLabel(skill),
            value: score.toStringAsFixed(1),
            fraction: score / _top,
            color: skill == weakest ? colors.danger : colors.coding,
            emphasised: skill == weakest,
            semanticLabel: AppStrings.skillSemantics(skillLabel(skill), score),
          ),
      ],
      footer: Text.rich(
        TextSpan(
          text: AppStrings.focusNext,
          children: [
            TextSpan(
              text: '${skillLabel(weakest)}. ',
              style: context.text.bodySmall.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: skillTip(weakest)),
          ],
        ),
      ),
    );
  }
}

class _BarCard extends StatelessWidget {
  const _BarCard({
    required this.title,
    required this.note,
    required this.bars,
    this.footer,
  });

  final String title;
  final String note;
  final List<Widget> bars;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final closing = footer;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MettleSpace.s4,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: MettleSpace.s3,
            runSpacing: MettleSpace.s1,
            children: [
              CardTitle(text: title),
              MetaTag(label: note),
            ],
          ),
          ...bars,
          if (closing != null)
            DefaultTextStyle.merge(
              style: context.text.bodySmall,
              child: closing,
            ),
        ],
      ),
    );
  }
}
