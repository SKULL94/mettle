import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../coding/domain/entities/coding_review.dart';
import '../../../coding/presentation/widgets/skill_label.dart';
import 'score_bar.dart';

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
              const CardTitle(text: AppStrings.codingSkills),
              MetaTag(label: AppStrings.averageOfRounds(rounds)),
            ],
          ),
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
              semanticLabel: AppStrings.skillSemantics(
                skillLabel(skill),
                score,
              ),
            ),
          Text.rich(
            TextSpan(
              text: AppStrings.focusNext,
              style: context.text.bodySmall,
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
        ],
      ),
    );
  }
}
