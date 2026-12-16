import 'package:flutter/material.dart';

import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/focus_ring.dart';
import '../../domain/entities/user_summary.dart';

class LevelSelector extends StatelessWidget {
  const LevelSelector({
    required this.selected,
    required this.onSelected,
    this.expand = false,
    super.key,
  });

  final Level selected;
  final ValueChanged<Level> onSelected;

  /// Shares the full width between the three levels.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final options = [
      for (final level in Level.values)
        _Option(
          level: level,
          selected: level == selected,
          onTap: () => onSelected(level),
        ),
    ];

    return Semantics(
      container: true,
      label: DashboardStrings.levelLabel,
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        spacing: MettleSpace.s2,
        children: expand
            ? [for (final option in options) Expanded(child: option)]
            : options,
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  static const _size = BoxConstraints(minWidth: 128, minHeight: 52);
  static const _narrow = BoxConstraints(minHeight: 52);

  final Level level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final compact = context.sizeClass.isCompact;

    return FocusRing(
      radius: MettleSpace.rMd,
      selected: selected,
      inGroup: true,
      semanticLabel: '${level.label}, ${level.years}',
      onTap: onTap,
      builder: (context, hovered, pressed) => AnimatedContainer(
        duration: context.motion(MettleMotion.fast),
        constraints: compact ? _narrow : _size,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? MettleSpace.s3 : MettleSpace.s4,
          vertical: MettleSpace.s2,
        ),
        decoration: BoxDecoration(
          color: selected ? colors.accentTint : colors.surfaceCard,
          borderRadius: BorderRadius.circular(MettleSpace.rMd),
          border: Border.all(
            color: switch (selected) {
              true => colors.accent,
              false when hovered => colors.borderStrong,
              false => colors.track,
            },
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Text(
              level.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styles.labelMedium,
            ),
            Text(
              compact ? level.shortYears : level.years,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styles.caption.copyWith(
                color: selected ? colors.accentTextHover : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
