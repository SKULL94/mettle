import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/no_clipboard.dart';
import 'code_controller.dart';
import 'indent_formatter.dart';

const _tab = '  ';
const _lineHeightFactor = 22 / 14;

/// A Dart editor on top of Flutter's own text field, so that typing behaves
/// like any other field on phones and in Safari.
class CodeEditor extends StatefulWidget {
  const CodeEditor({
    required this.controller,
    this.focusNode,
    this.readOnly = false,
    this.fontSize = 14,
    this.gutterWidth = 44,
    this.issueLines = const {},
    this.editedLines = const {},
    super.key,
  });

  final CodeController controller;
  final FocusNode? focusNode;
  final bool readOnly;
  final double fontSize;
  final double gutterWidth;

  /// Both are line numbers counted from 1.
  final Set<int> issueLines;
  final Set<int> editedLines;

  @override
  State<CodeEditor> createState() => _CodeEditorState();
}

class _CodeEditorState extends State<CodeEditor> {
  final _vertical = ScrollController();
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lineHeight = (widget.fontSize * _lineHeightFactor).roundToDouble();
    final style = TextStyle(
      fontFamily: MettleText.mono,
      fontSize: widget.fontSize,
      height: lineHeight / widget.fontSize,
      // The theme's letter spacing would make lines wider than measured.
      letterSpacing: 0,
      color: context.colors.textPrimary,
      // Ligatures would draw `=>` as one symbol with the cursor inside it.
      fontFeatures: const [FontFeature.disable('calt')],
    );

    final field = _field(style);
    final charWidth = _charWidth(style);

    return MediaQuery.withNoTextScaling(
      child: LayoutBuilder(
        builder: (context, box) => ListenableBuilder(
          listenable: widget.controller,
          child: field,
          builder: (context, child) {
            final lines = widget.controller.lineCount;
            final textWidth =
                (widget.controller.longestLine + 1) * charWidth +
                MettleSpace.s3 * 2;

            return SingleChildScrollView(
              controller: _vertical,
              child: SizedBox(
                height: math.max(
                  lines * lineHeight + MettleSpace.s3 * 2,
                  box.maxHeight,
                ),
                child: CustomPaint(
                  painter: _LinePainter(
                    colors: context.colors,
                    lineHeight: lineHeight,
                    currentLine: widget.readOnly
                        ? null
                        : widget.controller.line,
                    issueLines: widget.issueLines,
                    editedLines: widget.editedLines,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: widget.gutterWidth,
                        child: _LineNumbers(
                          lines: lines,
                          issueLines: widget.issueLines,
                          style: style,
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _horizontal,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: math.max(
                              textWidth,
                              box.maxWidth - widget.gutterWidth,
                            ),
                            child: child,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static double _charWidth(TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: 'm', style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Widget _field(TextStyle style) {
    return Shortcuts(
      shortcuts: noClipboardShortcuts,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.tab): () {
            if (!widget.readOnly) widget.controller.insert(_tab);
          },
        },
        child: Padding(
          padding: const EdgeInsets.all(MettleSpace.s3),
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            readOnly: widget.readOnly,
            style: style,
            strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
            cursorColor: context.colors.accent,
            decoration: null,
            expands: true,
            maxLines: null,
            textAlignVertical: TextAlignVertical.top,
            keyboardType: TextInputType.multiline,
            autocorrect: false,
            enableSuggestions: false,
            smartDashesType: SmartDashesType.disabled,
            smartQuotesType: SmartQuotesType.disabled,
            scrollPhysics: const NeverScrollableScrollPhysics(),
            contextMenuBuilder: (_, _) => const SizedBox.shrink(),
            inputFormatters: const [IndentFormatter()],
          ),
        ),
      ),
    );
  }
}

class _LineNumbers extends StatelessWidget {
  const _LineNumbers({
    required this.lines,
    required this.issueLines,
    required this.style,
  });

  final int lines;
  final Set<int> issueLines;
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
                  style: issueLines.contains(line)
                      ? TextStyle(color: colors.danger)
                      : null,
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

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.colors,
    required this.lineHeight,
    required this.currentLine,
    required this.issueLines,
    required this.editedLines,
  });

  final MettleColors colors;
  final double lineHeight;
  final int? currentLine;
  final Set<int> issueLines;
  final Set<int> editedLines;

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
    for (final line in editedLines) {
      fill(line, colors.accentTint8);
      fill(line, colors.accent, width: _editedBarWidth);
    }
    for (final line in issueLines) {
      fill(line, colors.danger.withValues(alpha: 0.08));
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.currentLine != currentLine ||
      old.lineHeight != lineHeight ||
      old.colors != colors ||
      !setEquals(old.issueLines, issueLines) ||
      !setEquals(old.editedLines, editedLines);
}
