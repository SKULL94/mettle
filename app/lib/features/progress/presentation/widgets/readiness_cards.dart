import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/interview_row.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../dashboard/domain/entities/readiness.dart';
import '../../../dashboard/domain/entities/user_summary.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../domain/entities/progress_overview.dart';
import 'round_score_card.dart';

class ReadinessCards extends StatelessWidget {
  const ReadinessCards({
    required this.summary,
    required this.readiness,
    required this.overview,
    required this.showCoding,
    super.key,
  });

  final UserSummary summary;

  /// For the level chosen on the dashboard; the other cards cover them all.
  final Readiness? readiness;
  final ProgressOverview overview;
  final bool showCoding;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _OverallCard(readiness: readiness),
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
  const _OverallCard({required this.readiness});

  static const _scoreSize = 48.0;

  final Readiness? readiness;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final readiness = this.readiness;
    final score = readiness?.score;

    return Container(
      padding: EdgeInsets.all(context.cardPadding),
      decoration: BoxDecoration(
        color: colors.accentTint8,
        borderRadius: BorderRadius.circular(MettleSpace.rLg),
        border: Border.all(color: colors.accentBorder40),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MettleSpace.s2,
        children: [
          Text(
            readiness == null
                ? AppStrings.overallReadiness
                : AppStrings.overallReadinessAt(readiness.level.label),
            style: styles.overline.copyWith(color: colors.accentText),
          ),
          if (score == null)
            Text(
              readiness == null ? AppStrings.noScore : AppStrings.noScoreYet,
              style: styles.titleLarge,
            )
          else
            Wrap(
              spacing: MettleSpace.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '$score',
                  style: styles.display.copyWith(fontSize: _scoreSize),
                ),
                Text(AppStrings.outOf100, style: styles.bodyMedium),
              ],
            ),
          if (readiness != null) ...[
            ?_pill(context, readiness),
            Text(_advice(readiness), style: styles.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget? _pill(BuildContext context, Readiness readiness) {
    final band = readiness.band;
    if (band == null) return null;
    if (readiness.stage == ReadinessStage.estimate) {
      return StatusPill(
        label: DashboardStrings.earlyEstimate,
        color: context.colors.textStrong,
      );
    }
    return StatusPill(label: bandWordOf(band), color: bandColor(context, band));
  }

  String _advice(Readiness readiness) => switch (readiness.stage) {
    ReadinessStage.notStarted => AppStrings.readinessNone,
    ReadinessStage.partial => DashboardStrings.partialBody(
      codingDone: readiness.coding.count > 0,
      codingOffered: readiness.codingOffered,
      countsEqually: readiness.rules.countsEqually,
    ),
    ReadinessStage.estimate => DashboardStrings.estimateBody(
      readiness.totalSessions,
      readiness.sessionsToVerdict,
    ),
    ReadinessStage.verdict => DashboardStrings.verdictBody(
      readiness.totalSessions,
      readiness.theory.count,
      readiness.coding.count,
    ),
  };
}
