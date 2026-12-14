import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../domain/code/line_diff.dart';
import 'code_editor.dart';

class ChangesView extends StatelessWidget {
  const ChangesView({required this.diff, required this.fontSize, super.key});

  final List<DiffLine> diff;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: MettleSpace.s3),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final line in diff)
                    _ChangedLine(line: line, fontSize: fontSize),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChangedLine extends StatelessWidget {
  const _ChangedLine({required this.line, required this.fontSize});

  final DiffLine line;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (mark, color) = switch (line.kind) {
      DiffKind.removed => ('−', colors.danger),
      DiffKind.added => ('+', colors.success),
      DiffKind.same => (' ', null),
    };

    return Container(
      height: codeLineHeight(fontSize),
      color: color?.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(horizontal: MettleSpace.s3),
      alignment: Alignment.centerLeft,
      child: Text(
        '$mark ${line.text}',
        softWrap: false,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: MettleText.mono,
          fontSize: fontSize,
          letterSpacing: 0,
          color: color ?? colors.textTertiary,
          fontFeatures: const [FontFeature.disable('calt')],
        ),
      ),
    );
  }
}
