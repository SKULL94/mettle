import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/size_class.dart';
import '../../domain/entities/key_point_result.dart';

/// The answer-key checklist for one question: each key point marked covered,
/// partly covered or missed, with the words from the answer that earned it.
class KeyPointsList extends StatelessWidget {
  const KeyPointsList({required this.points, super.key});

  final List<KeyPointResult> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final covered = points
        .where((p) => p.status == KeyPointStatus.covered)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.keyPointsLabel, style: theme.textTheme.labelSmall),
        const SizedBox(height: AppDimens.xs),
        Text(
          AppStrings.keyPointsCovered(covered, points.length),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppDimens.sm),
        for (final point in points) KeyPointRow(point: point),
      ],
    );
  }
}

class KeyPointRow extends StatelessWidget {
  const KeyPointRow({
    required this.point,
    this.showStatusLabel = false,
    super.key,
  });

  static const statusLabelWidth = 104.0;
  static const compactStatusLabelWidth = 72.0;

  final KeyPointResult point;
  final bool showStatusLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    final (icon, color, label) = switch (point.status) {
      KeyPointStatus.covered => (
        Icons.check_circle_rounded,
        colors.success,
        AppStrings.keyPointCovered,
      ),
      KeyPointStatus.partial => (
        Icons.timelapse_rounded,
        colors.warning,
        AppStrings.keyPointPartial,
      ),
      KeyPointStatus.missed => (
        Icons.cancel_rounded,
        colors.danger,
        AppStrings.keyPointMissed,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.sm),
      child: Semantics(
        label: '$label: ${point.text}',
        excludeSemantics: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppDimens.iconMd, color: color),
            const SizedBox(width: AppDimens.sm),
            if (showStatusLabel) ...[
              SizedBox(
                width: context.sizeClass.isCompact
                    ? compactStatusLabelWidth
                    : statusLabelWidth,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(color: color),
                ),
              ),
              const SizedBox(width: AppDimens.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(point.text, style: theme.textTheme.bodyMedium),
                  if (point.evidence.isNotEmpty) ...[
                    const SizedBox(height: AppDimens.xs),
                    Text(
                      '“${point.evidence}”',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: colors.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A model answer, collapsed until asked for so the score is read first.
class StrongAnswerPanel extends StatefulWidget {
  const StrongAnswerPanel({required this.answer, super.key});

  final String answer;

  @override
  State<StrongAnswerPanel> createState() => _StrongAnswerPanelState();
}

class _StrongAnswerPanelState extends State<StrongAnswerPanel> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _open = !_open),
          icon: Icon(
            _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
          ),
          label: Text(
            _open ? AppStrings.hideStrongAnswer : AppStrings.showStrongAnswer,
          ),
        ),
        if (_open)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimens.md),
            decoration: BoxDecoration(
              color: context.colors.surfaceRaised,
              borderRadius: BorderRadius.circular(AppDimens.radius),
            ),
            child: SelectableText(
              widget.answer,
              style: theme.textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }
}
