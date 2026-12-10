import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/score_ring.dart';
import 'rubric_bars.dart';

class OverallScoreCard extends StatelessWidget {
  const OverallScoreCard({
    required this.overall,
    required this.dimensions,
    super.key,
  });

  final int overall;
  final List<RubricDimension> dimensions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.lg),
        child: Column(
          children: [
            ScoreRing(score: overall, size: AppDimens.scoreRingHero),
            const SizedBox(height: AppDimens.lg),
            Text(
              _note(dimensions),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppDimens.md),
            Text(
              AppStrings.gradedByAi,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }

  static String _note(List<RubricDimension> dimensions) {
    final ranked = dimensions.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final strongest = ranked.first;
    final weakest = ranked.last;

    if (strongest.value == 0) return AppStrings.evaluatorNoteUnscored;
    if (strongest.value == weakest.value) {
      return strongest.value <= 1
          ? AppStrings.evaluatorNoteFloor
          : AppStrings.evaluatorNoteBalanced;
    }

    return AppStrings.evaluatorNote(
      strongest.label.toLowerCase(),
      weakest.label.toLowerCase(),
    );
  }
}
