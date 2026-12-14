import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';

class ScoreBar extends StatelessWidget {
  const ScoreBar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
    required this.semanticLabel,
    this.emphasised = false,
    super.key,
  });

  static const _height = 6.0;
  static const _valueWidth = 36.0;

  final String label;
  final String value;
  final double fraction;
  final Color color;
  final String semanticLabel;

  /// Colours the label and the value as well as the bar.
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final ink = emphasised ? color : colors.textPrimary;

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(label, style: styles.bodyMedium.copyWith(color: ink)),
            ),
            const SizedBox(width: MettleSpace.s3),
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(MettleSpace.rFull),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: _height,
                  backgroundColor: colors.borderDefault,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: MettleSpace.s3),
            SizedBox(
              width: _valueWidth,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: styles.monoMedium.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
