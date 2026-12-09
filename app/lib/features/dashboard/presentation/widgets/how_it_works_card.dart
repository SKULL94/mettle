import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/boxes.dart';
import '../../../../core/widgets/mettle/surface_card.dart';

typedef _Step = ({String title, String body, String short});

const _steps = <_Step>[
  (
    title: AppStrings.howStep1Title,
    body: AppStrings.howStep1Body,
    short: AppStrings.howStep1Short,
  ),
  (
    title: AppStrings.howStep2Title,
    body: AppStrings.howStep2Body,
    short: AppStrings.howStep2Short,
  ),
  (
    title: AppStrings.howStep3Title,
    body: AppStrings.howStep3Body,
    short: AppStrings.howStep3Short,
  ),
];

class HowItWorksCard extends StatelessWidget {
  const HowItWorksCard({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = context.sizeClass.isCompact;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardTitle(text: AppStrings.howItWorks),
          const SizedBox(height: MettleSpace.s4),
          for (final (index, step) in _steps.indexed) ...[
            if (index > 0) const SizedBox(height: MettleSpace.s4),
            _StepRow(index: index + 1, step: step, compact: compact),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.index,
    required this.step,
    required this.compact,
  });

  final int index;
  final _Step step;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;

    return Row(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        StepNumber(value: index),
        const SizedBox(width: MettleSpace.s3),
        Expanded(
          child: compact
              ? Text(step.short, style: styles.bodyMedium)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step.title, style: styles.labelLarge),
                    const SizedBox(height: MettleSpace.s1),
                    Text(step.body, style: styles.bodyMedium),
                  ],
                ),
        ),
      ],
    );
  }
}
