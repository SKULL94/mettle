import 'package:flutter/material.dart';

import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../domain/entities/readiness.dart';
import '../../domain/entities/user_summary.dart';

enum _Progress { done, next, later }

/// What is done and what is left before there is a score.
class ReadinessChecklist extends StatelessWidget {
  const ReadinessChecklist({required this.readiness, super.key});

  final Readiness readiness;

  @override
  Widget build(BuildContext context) {
    final codingDone = readiness.coding.count > 0;
    final (done, missing) = codingDone
        ? (DashboardStrings.step2, DashboardStrings.step1)
        : (DashboardStrings.step1, DashboardStrings.step2);
    final available = codingDone || readiness.codingOffered;
    final more = readiness.sessionsToVerdict - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          _Item(label: done, progress: _Progress.done),
          _Item(
            label: available
                ? DashboardStrings.next(missing)
                : DashboardStrings.soon(missing),
            progress: available ? _Progress.next : _Progress.later,
          ),
          if (more > 0)
            _Item(
              label: DashboardStrings.moreForVerdict(more),
              progress: _Progress.later,
            ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.label, required this.progress});

  final String label;
  final _Progress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, iconColor, textColor) = switch (progress) {
      _Progress.done => (
        Icons.check_rounded,
        colors.success,
        colors.textStrong,
      ),
      _Progress.next => (
        Icons.circle_outlined,
        colors.accent,
        colors.textPrimary,
      ),
      _Progress.later => (
        Icons.circle_outlined,
        colors.borderStrong,
        colors.textTertiary,
      ),
    };

    return Row(
      spacing: 10,
      children: [
        Icon(icon, size: MettleSpace.iconNav, color: iconColor),
        Expanded(
          child: Text(
            label,
            style: context.text.bodyMedium.copyWith(
              color: textColor,
              fontWeight: progress == _Progress.next ? FontWeight.w600 : null,
            ),
          ),
        ),
      ],
    );
  }
}

class BandLegend extends StatelessWidget {
  const BandLegend({required this.rules, super.key});

  final ScoringRules rules;

  @override
  Widget build(BuildContext context) {
    final bands = [
      (
        ReadinessBand.needsWork,
        DashboardStrings.needsWorkBand(rules.developingMin),
      ),
      (
        ReadinessBand.developing,
        DashboardStrings.developingBand(rules.developingMin, rules.readyMin),
      ),
      (
        ReadinessBand.interviewReady,
        DashboardStrings.readyBand(rules.readyMin),
      ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MettleSpace.s2,
      children: [
        for (final (band, label) in bands)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: bandColor(context, band),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(label, style: context.text.caption),
              ],
            ),
          ),
      ],
    );
  }
}
