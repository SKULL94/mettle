import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/dashed_border.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../../core/widgets/sparkline.dart';
import '../../../coding/presentation/widgets/skill_label.dart';
import '../../../dashboard/domain/entities/user_summary.dart';
import '../../../sessions/domain/entities/session_round.dart';
import 'round_marker.dart';

/// Where the user stands on one round type, or a nudge to try it.
class RoundScoreCard extends StatelessWidget {
  const RoundScoreCard({
    required this.round,
    required this.summary,
    required this.trend,
    super.key,
  });

  final SessionRound round;
  final UserSummary summary;
  final List<int> trend;

  bool get _isCoding => round == SessionRound.coding;

  @override
  Widget build(BuildContext context) {
    final stats = _isCoding ? summary.coding : summary.theory;
    final score = _isCoding ? summary.codingScore : summary.theoryScore;

    if (score == null && stats.total == 0) {
      return _NotTriedCard(
        round: round,
        onStart: () => context.go(AppRoutes.dashboard),
      );
    }

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Heading(round: round),
          const SizedBox(height: MettleSpace.s2),
          if (score == null)
            Text(AppStrings.noScoreYet, style: context.text.titleLarge)
          else
            _Score(score: score, change: stats.change, isCoding: _isCoding),
          if (trend.length > 1) ...[
            const SizedBox(height: MettleSpace.s3),
            Sparkline(values: trend, color: roundColor(context, round)),
          ],
          const SizedBox(height: MettleSpace.s3),
          Text(_footer(stats), style: context.text.bodySmall),
        ],
      ),
    );
  }

  String _footer(RoundStats stats) {
    final weakest = summary.weakestSkill;
    final parts = _isCoding
        ? [
            AppStrings.scoredRounds(stats.scored, stats.skipped),
            if (weakest != null) AppStrings.weakestSkill(skillLabel(weakest)),
          ]
        : [
            if (stats.counted > 1) AppStrings.averageOfLast(stats.counted),
            AppStrings.interviewCount(stats.total),
          ];
    return parts.join(AppStrings.metaSeparator);
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.round});

  final SessionRound round;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundMarker(round: round),
        const SizedBox(width: MettleSpace.s2),
        Flexible(
          child: Text(
            round == SessionRound.coding
                ? AppStrings.codingCard
                : AppStrings.theoryCard,
            style: context.text.overline,
          ),
        ),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({
    required this.score,
    required this.change,
    required this.isCoding,
  });

  static const _scoreSize = 40.0;

  final int score;
  final int? change;
  final bool isCoding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final points = change;

    return Wrap(
      spacing: MettleSpace.s3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$score', style: styles.display.copyWith(fontSize: _scoreSize)),
        if (points != null)
          Text(
            isCoding
                ? AppStrings.changeOnLastRound(points)
                : AppStrings.changeOnPrevious(points),
            style: styles.link.copyWith(
              color: switch (points) {
                > 0 => colors.success,
                < 0 => colors.danger,
                _ => colors.textSecondary,
              },
            ),
          ),
      ],
    );
  }
}

class _NotTriedCard extends StatelessWidget {
  const _NotTriedCard({required this.round, required this.onStart});

  final SessionRound round;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final isCoding = round == SessionRound.coding;

    return DashedBorder(
      color: context.colors.borderStrong,
      radius: MettleSpace.rLg,
      child: Container(
        padding: EdgeInsets.all(context.cardPadding),
        decoration: BoxDecoration(
          color: context.colors.surfaceCard,
          borderRadius: BorderRadius.circular(MettleSpace.rLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Heading(round: round),
            const SizedBox(height: MettleSpace.s2),
            Text(AppStrings.notTriedYet, style: styles.titleLarge),
            const SizedBox(height: MettleSpace.s2),
            Text(
              isCoding ? AppStrings.tryCoding : AppStrings.tryTheory,
              style: styles.bodySmall,
            ),
            const SizedBox(height: MettleSpace.s4),
            PrimaryButton(
              label: isCoding
                  ? AppStrings.startACodingRound
                  : AppStrings.startAnInterview,
              size: ButtonSize.medium,
              onPressed: onStart,
            ),
          ],
        ),
      ),
    );
  }
}
