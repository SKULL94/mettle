import 'package:flutter/material.dart';

import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../domain/entities/readiness.dart';

class ScoringCard extends StatelessWidget {
  const ScoringCard({required this.rules, super.key});

  static const _labelWidth = 52.0;

  final ScoringRules rules;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final theory = (rules.theoryWeight * 100).round();
    final coding = (rules.codingWeight * 100).round();
    final rows = [
      (
        DashboardStrings.weights(theory, coding),
        DashboardStrings.weightsBody(theory, coding),
      ),
      (
        DashboardStrings.window(rules.window),
        DashboardStrings.windowBody(rules.window),
      ),
      (
        DashboardStrings.verdictAfter(rules.verdictSessions),
        DashboardStrings.verdictAfterBody(rules.verdictSessions),
      ),
    ];

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MettleSpace.s4,
        children: [
          const CardTitle(text: DashboardStrings.scoringTitle),
          for (final (label, body) in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: MettleSpace.s3,
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text(
                    label,
                    style: styles.link.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 21 / 13,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    body,
                    style: styles.bodyMedium.copyWith(
                      color: context.colors.textStrong,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
