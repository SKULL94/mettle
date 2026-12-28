import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/focus_ring.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../domain/entities/readiness.dart';

class TopicChips extends StatelessWidget {
  const TopicChips({
    required this.topics,
    required this.columns,
    required this.rules,
    required this.onSelected,
    super.key,
  });

  final List<ReadinessTopic> topics;
  final int columns;
  final ScoringRules rules;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: MettleSpace.s2,
    children: [
      for (var start = 0; start < topics.length; start += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: MettleSpace.s2,
            children: [
              for (var index = start; index < start + columns; index++)
                Expanded(
                  child: index < topics.length
                      ? _Chip(
                          topic: topics[index],
                          rules: rules,
                          onTap: () => onSelected(topics[index].id),
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.topic, required this.rules, required this.onTap});

  static const _radius = 10.0;
  static const _dot = 6.0;

  final ReadinessTopic topic;
  final ScoringRules rules;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final score = topic.lastScore;
    final status = score == null
        ? AppStrings.notTriedYet
        : DashboardStrings.lastScore(score);

    return FocusRing(
      radius: _radius,
      semanticLabel: '${topic.name}, $status',
      onTap: onTap,
      builder: (context, hovered, pressed) => AnimatedContainer(
        duration: context.motion(MettleMotion.fast),
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: pressed ? colors.surfacePressed : colors.surfaceRaised,
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(
            color: hovered ? colors.borderStrong : colors.borderDefault,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            Text(topic.name, style: styles.labelMedium.copyWith(height: 1.3)),
            Row(
              spacing: 6,
              children: [
                Container(
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: score == null
                        ? colors.borderStrong
                        : bandColor(context, rules.bandOf(score)),
                  ),
                ),
                Expanded(child: Text(status, style: styles.caption)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
