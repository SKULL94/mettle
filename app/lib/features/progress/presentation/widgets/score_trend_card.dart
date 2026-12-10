import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../../sessions/domain/entities/session_summary.dart';
import '../../../sessions/presentation/widgets/round_chip.dart';
import 'round_marker.dart';
import 'score_trend_chart.dart';

class ScoreTrendCard extends StatelessWidget {
  const ScoreTrendCard({required this.sessions, super.key});

  static const _maxPoints = 30;

  /// Newest first.
  final List<SessionSummary> sessions;

  @override
  Widget build(BuildContext context) {
    final scored = sessions
        .where((session) => !session.allSkipped)
        .take(_maxPoints)
        .toList()
        .reversed;

    final series = [
      for (final round in SessionRound.values)
        if (scored.where((session) => session.round == round).toList()
            case final sessions when sessions.isNotEmpty)
          TrendSeries(
            round: round,
            color: roundColor(context, round),
            points: [
              for (final session in sessions)
                (
                  at: session.completedAt.toLocal(),
                  score: session.overallScore,
                ),
            ],
          ),
    ];

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: MettleSpace.s4,
            runSpacing: MettleSpace.s2,
            children: [
              const CardTitle(text: AppStrings.scoreTrend),
              Wrap(
                spacing: MettleSpace.s4,
                children: [for (final line in series) _LegendItem(line: line)],
              ),
            ],
          ),
          const SizedBox(height: MettleSpace.s4),
          if (series.isEmpty)
            Text(AppStrings.trendEmpty, style: context.text.bodyMedium)
          else
            Semantics(
              label: [
                for (final line in series)
                  AppStrings.trendSemantics(roundName(line.round), [
                    for (final point in line.points) point.score,
                  ]),
              ].join('. '),
              child: ScoreTrendChart(series: series),
            ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.line});

  final TrendSeries line;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RoundMarker(round: line.round),
        const SizedBox(width: MettleSpace.s2),
        Text(roundName(line.round), style: context.text.bodySmall),
      ],
    );
  }
}
