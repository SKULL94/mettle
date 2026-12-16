import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../domain/entities/readiness.dart';
import 'panel_columns.dart';
import 'readiness_panel.dart';

/// Shown until the first session at this level is finished.
class ReadinessHero extends StatelessWidget {
  const ReadinessHero({
    required this.readiness,
    required this.freeFirst,
    required this.onStart,
    required this.onHowScored,
    super.key,
  });

  static const _bodyMaxWidth = 520.0;

  final Readiness readiness;
  final bool freeFirst;
  final VoidCallback? onStart;
  final VoidCallback onHowScored;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;

    return PanelSurface(
      hero: true,
      child: PanelColumns(
        startMinWidth: 440,
        alignment: CrossAxisAlignment.center,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Text(DashboardStrings.heroEyebrow, style: styles.eyebrow),
            Semantics(
              header: true,
              child: Text(DashboardStrings.heroTitle, style: styles.heroTitle),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _bodyMaxWidth),
              child: Text(
                DashboardStrings.heroBody,
                style: styles.bodyLarge.copyWith(height: 1.6),
              ),
            ),
            if (freeFirst && onStart != null)
              StatusPill(
                label: AppStrings.firstFreeBadgeShort,
                color: context.colors.success,
              ),
            const SizedBox.shrink(),
            Wrap(
              spacing: MettleSpace.s5,
              runSpacing: MettleSpace.s3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (onStart != null)
                  PrimaryButton(
                    label: DashboardStrings.heroButton,
                    onPressed: onStart,
                  ),
                TextLink(
                  label: DashboardStrings.heroLink,
                  large: true,
                  onTap: onHowScored,
                ),
              ],
            ),
          ],
        ),
        end: const _StepsCard(),
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard();

  static const _steps = [
    (DashboardStrings.step1, DashboardStrings.step1Body),
    (DashboardStrings.step2, DashboardStrings.step2Body),
    (DashboardStrings.step3, DashboardStrings.step3Body),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(MettleSpace.s6),
      decoration: BoxDecoration(
        color: colors.heroInset,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.heroInsetBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        children: [
          Text(
            DashboardStrings.stepsTitle,
            style: context.text.labelMedium.copyWith(color: colors.textStrong),
          ),
          for (final (index, step) in _steps.indexed)
            _Step(number: index + 1, title: step.$1, body: step.$2),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});

  static const _size = 28.0;

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final current = number == 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Container(
          width: _size,
          height: _size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: current ? colors.accent : colors.borderStrong,
              width: 1.5,
            ),
          ),
          child: Text(
            '$number',
            style: styles.link.copyWith(
              color: current ? colors.accentText : colors.textTertiary,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(title, style: styles.labelLarge),
              Text(
                body,
                style: styles.bodySmall.copyWith(color: colors.textTertiary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
