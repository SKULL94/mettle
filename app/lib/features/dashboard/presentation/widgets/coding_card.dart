import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../domain/entities/readiness.dart';
import 'code_preview.dart';
import 'relative_day.dart';
import 'round_header.dart';

class CodingCard extends StatelessWidget {
  const CodingCard({
    required this.readiness,
    required this.offered,
    required this.starting,
    required this.onStart,
    super.key,
  });

  final Readiness? readiness;
  final bool offered;
  final bool starting;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final readiness = this.readiness;
    final isNext = readiness?.nextStep.kind == NextStepKind.coding;
    final onPressed = offered ? onStart : null;

    return SurfaceCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [
              const RoundHeader(
                icon: Icons.code_rounded,
                title: DashboardStrings.codingTitle,
                body: DashboardStrings.codingBody,
                badge: DashboardStrings.codingNew,
              ),
              const _Format(),
              const CodePreview(),
              if (readiness != null) _LastRound(readiness: readiness),
            ],
          ),
          if (!offered)
            Text(DashboardStrings.codingSoon, style: context.text.bodyMedium)
          else if (isNext)
            PrimaryButton(
              label: DashboardStrings.startCoding,
              fullWidth: true,
              busy: starting,
              onPressed: onPressed,
            )
          else
            SecondaryButton(
              label: DashboardStrings.startCoding,
              fullWidth: true,
              accent: true,
              busy: starting,
              onPressed: onPressed,
            ),
        ],
      ),
    );
  }
}

class _Format extends StatelessWidget {
  const _Format();

  static const _rows = [
    (Icons.edit_outlined, DashboardStrings.codingWrite),
    (Icons.search_rounded, DashboardStrings.codingBug),
    (Icons.laptop_rounded, DashboardStrings.codingDevice),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      spacing: MettleSpace.s3,
      children: [
        for (final (icon, label) in _rows)
          Row(
            spacing: MettleSpace.s3,
            children: [
              Icon(icon, size: MettleSpace.iconNav, color: colors.textTertiary),
              Expanded(
                child: Text(
                  label,
                  style: context.text.bodyMedium.copyWith(
                    color: colors.textStrong,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _LastRound extends StatelessWidget {
  const _LastRound({required this.readiness});

  final Readiness readiness;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final SideScore(:lastScore, :lastAt) = readiness.coding;

    return Container(
      padding: const EdgeInsets.all(MettleSpace.s4),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(MettleSpace.rMd),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Row(
        spacing: MettleSpace.s3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(DashboardStrings.lastCoding, style: styles.caption),
                Text(
                  lastAt == null
                      ? AppStrings.notTriedYet
                      : '${readiness.level.label} · ${relativeDayInline(lastAt)}',
                  style: styles.labelMedium,
                ),
              ],
            ),
          ),
          Text(
            lastScore == null ? AppStrings.noScore : '$lastScore',
            style: styles.score.copyWith(
              fontSize: 26,
              color: lastScore == null
                  ? colors.textDisabled
                  : bandColor(context, readiness.rules.bandOf(lastScore)),
            ),
          ),
        ],
      ),
    );
  }
}
