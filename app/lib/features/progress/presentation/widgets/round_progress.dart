import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/score_colors.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../interview/presentation/widgets/rubric_bars.dart';
import '../../domain/entities/progress_overview.dart';
import 'topic_mastery_list.dart';
import 'trend_card.dart';

/// Interview and coding progress, side by side on a wide window.
class RoundProgress extends StatelessWidget {
  const RoundProgress({required this.overview, super.key});

  final ProgressOverview overview;

  @override
  Widget build(BuildContext context) {
    final scores = overview.codingScores;

    return PaneRow(
      stacked: !context.isWideWindow,
      panes: [
        (
          flex: 1,
          child: _Round(
            title: AppStrings.roundInterview,
            trend: overview.trend,
            emptyMessage: AppStrings.progressNoInterviews,
            detail: overview.mastery.isEmpty
                ? null
                : TopicMasteryList(mastery: overview.mastery),
          ),
        ),
        (
          flex: 1,
          child: _Round(
            title: AppStrings.roundCoding,
            trend: overview.codingTrend,
            emptyMessage: AppStrings.progressNoCoding,
            detail: scores == null
                ? null
                : WebCard(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.md,
                      AppDimens.md,
                      AppDimens.md,
                      0,
                    ),
                    child: RubricBars(dimensions: codingDimensions(scores)),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.title,
    required this.trend,
    required this.emptyMessage,
    required this.detail,
  });

  final String title;
  final List<int> trend;
  final String emptyMessage;
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          trailing: MetaTag(label: AppStrings.sessionCount(trend.length)),
        ),
        const SizedBox(height: AppDimens.md),
        switch (trend) {
          [] => WebCard(child: Text(emptyMessage)),
          [final score] => _OnlyScore(score: score),
          _ => TrendCard(trend: trend),
        },
        if (detail case final detail?) ...[
          const SizedBox(height: AppDimens.md),
          detail,
        ],
      ],
    );
  }
}

/// Stands in for the trend until there are two scores to compare.
class _OnlyScore extends StatelessWidget {
  const _OnlyScore({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WebCard(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.latestScore, style: theme.textTheme.labelSmall),
          const SizedBox(height: AppDimens.sm),
          Text(
            '$score',
            style: theme.textTheme.displaySmall?.copyWith(
              color: context.scoreColors.forScore(score),
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(AppStrings.trendNeedsMore, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
