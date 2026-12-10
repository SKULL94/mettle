import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/interview_row.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../dashboard/domain/entities/user_summary.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../domain/entities/progress_overview.dart';
import 'round_score_card.dart';

class ReadinessCards extends StatelessWidget {
  const ReadinessCards({
    required this.summary,
    required this.overview,
    required this.showCoding,
    super.key,
  });

  final UserSummary summary;
  final ProgressOverview overview;
  final bool showCoding;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _OverallCard(summary: summary, showCoding: showCoding),
      RoundScoreCard(
        round: SessionRound.interview,
        summary: summary,
        trend: overview.trend,
      ),
      if (showCoding)
        RoundScoreCard(
          round: SessionRound.coding,
          summary: summary,
          trend: overview.codingTrend,
        ),
    ];

    if (!context.isWideWindow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MettleSpace.s4,
        children: cards,
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MettleSpace.s4,
        children: [for (final card in cards) Expanded(child: card)],
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.summary, required this.showCoding});

  static const _scoreSize = 48.0;

  final UserSummary summary;
  final bool showCoding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final score = summary.readiness;
    final band = summary.readinessBand;

    return Container(
      padding: EdgeInsets.all(context.cardPadding),
      decoration: BoxDecoration(
        color: colors.accentTint8,
        borderRadius: BorderRadius.circular(MettleSpace.rLg),
        border: Border.all(color: colors.accentBorder40),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.overallReadiness,
            style: styles.overline.copyWith(color: colors.accentText),
          ),
          const SizedBox(height: MettleSpace.s2),
          Wrap(
            spacing: MettleSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                score == null ? AppStrings.noScoreYet : '$score',
                style: score == null
                    ? styles.titleLarge
                    : styles.display.copyWith(fontSize: _scoreSize),
              ),
              if (score != null)
                Text(AppStrings.outOf100, style: styles.bodyMedium),
            ],
          ),
          if (band != null) ...[
            const SizedBox(height: MettleSpace.s2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusPill(
                  label: bandWordOf(band),
                  color: bandColor(context, band),
                ),
              ],
            ),
          ],
          const SizedBox(height: MettleSpace.s3),
          Text(_advice, style: styles.bodySmall),
        ],
      ),
    );
  }

  String get _advice => switch ((summary.theoryScore, summary.codingScore)) {
    (null, null) => AppStrings.readinessNone,
    (_, null) when !showCoding => AppStrings.readinessInterviews,
    (_, null) => AppStrings.readinessTheoryOnly,
    (null, _) => AppStrings.readinessCodingOnly,
    (final theory?, final coding?) when theory == coding =>
      AppStrings.readinessBoth,
    (final theory?, final coding?) =>
      '${AppStrings.readinessBoth} '
          '${AppStrings.holdingBack(theory < coding ? AppStrings.theory : AppStrings.coding)}',
  };
}
