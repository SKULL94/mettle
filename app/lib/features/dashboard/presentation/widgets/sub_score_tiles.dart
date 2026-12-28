import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/dashed_border.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../domain/entities/readiness.dart';
import 'relative_day.dart';

class SubScoreTiles extends StatelessWidget {
  const SubScoreTiles({required this.readiness, super.key});

  final Readiness readiness;

  @override
  Widget build(BuildContext context) {
    final showDate = readiness.stage == ReadinessStage.partial;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MettleSpace.s3,
        children: [
          Expanded(
            child: _Tile(
              label: AppStrings.theory,
              side: readiness.theory,
              count: DashboardStrings.interviews(readiness.theory.count),
              showDate: showDate,
            ),
          ),
          Expanded(
            child: _Tile(
              label: AppStrings.coding,
              side: readiness.coding,
              count: DashboardStrings.rounds(readiness.coding.count),
              showDate: showDate,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.side,
    required this.count,
    required this.showDate,
  });

  final String label;
  final SideScore side;
  final String count;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final band = side.band;
    final lastAt = side.lastAt;
    final taken = side.score != null && band != null;
    final value = taken ? '${side.score}' : AppStrings.noScore;
    final detail = switch (lastAt) {
      _ when !taken => DashboardStrings.notTaken,
      final date? when showDate => '$count · ${relativeDayInline(date)}',
      _ => count,
    };

    final content = Padding(
      padding: const EdgeInsets.all(MettleSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            label,
            style: styles.bodySmall.copyWith(
              color: colors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: styles.score.copyWith(
              color: taken ? bandColor(context, band) : colors.textDisabled,
            ),
          ),
          Text(detail, style: styles.caption),
        ],
      ),
    );

    return Semantics(
      label: taken
          ? DashboardStrings.tile(label, value, detail)
          : DashboardStrings.emptyTile(label),
      child: ExcludeSemantics(
        child: taken
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceRaised,
                  borderRadius: BorderRadius.circular(MettleSpace.rMd),
                  border: Border.all(color: colors.borderDefault),
                ),
                child: content,
              )
            : DashedBorder(
                color: colors.borderStrong,
                radius: MettleSpace.rMd,
                child: content,
              ),
      ),
    );
  }
}
