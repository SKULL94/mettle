import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';

class CodeLineNumbers extends StatelessWidget {
  const CodeLineNumbers({
    required this.lines,
    required this.issueLines,
    required this.highlightLines,
    required this.style,
    super.key,
  });

  final int lines;
  final Set<int> issueLines;
  final Set<int> highlightLines;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(
          top: MettleSpace.s3,
          right: MettleSpace.s1,
        ),
        child: Text.rich(
          TextSpan(
            style: style.copyWith(color: colors.textTertiary),
            children: [
              for (var line = 1; line <= lines; line++)
                TextSpan(
                  text: line == lines ? '$line' : '$line\n',
                  style: switch (line) {
                    _ when issueLines.contains(line) => TextStyle(
                      color: colors.danger,
                    ),
                    _ when highlightLines.contains(line) => TextStyle(
                      color: colors.accentText,
                    ),
                    _ => null,
                  },
                ),
            ],
          ),
          strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}

class CodeLinePainter extends CustomPainter {
  const CodeLinePainter({
    required this.colors,
    required this.lineHeight,
    required this.currentLine,
    required this.issueLines,
    required this.editedLines,
    required this.highlightLines,
  });

  final MettleColors colors;
  final double lineHeight;
  final int? currentLine;
  final Set<int> issueLines;
  final Set<int> editedLines;
  final Set<int> highlightLines;

  static const _editedBarWidth = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    void fill(int line, Color color, {double? width}) => canvas.drawRect(
      Rect.fromLTWH(
        0,
        MettleSpace.s3 + (line - 1) * lineHeight,
        width ?? size.width,
        lineHeight,
      ),
      Paint()..color = color,
    );

    if (currentLine case final line?) fill(line, colors.surfaceRaised);
    for (final line in highlightLines) {
      fill(line, colors.accentTint12);
    }
    for (final line in editedLines) {
      fill(line, colors.accentTint8);
      fill(line, colors.accent, width: _editedBarWidth);
    }
    for (final line in issueLines) {
      fill(line, colors.danger.withValues(alpha: 0.08));
    }
  }

  @override
  bool shouldRepaint(CodeLinePainter old) =>
      old.currentLine != currentLine ||
      old.lineHeight != lineHeight ||
      old.colors != colors ||
      !setEquals(old.issueLines, issueLines) ||
      !setEquals(old.editedLines, editedLines) ||
      !setEquals(old.highlightLines, highlightLines);
}
