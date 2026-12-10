import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/no_clipboard.dart';
import 'code_controller.dart';
import 'code_lines.dart';
import 'indent_formatter.dart';

const codeIndent = '  ';
const _lineHeightFactor = 22 / 14;
const maxCodeLength = 8000;

double codeLineHeight(double fontSize) =>
    (fontSize * _lineHeightFactor).roundToDouble();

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
    this.highlightLines = const {},
    this.firstLine = 1,
    super.key,
  });

  final CodeController controller;
  final FocusNode? focusNode;
  final bool readOnly;
  final double fontSize;
  final double gutterWidth;

  /// These are line numbers counted from 1.
  final Set<int> issueLines;
  final Set<int> editedLines;
  final Set<int> highlightLines;

  /// The line to open at.
  final int firstLine;

  @override
  State<CodeEditor> createState() => _CodeEditorState();
}

class _CodeEditorState extends State<CodeEditor> {
  late final _vertical = ScrollController(
    initialScrollOffset:
        (widget.firstLine - 1) * codeLineHeight(widget.fontSize),
  );
  final _horizontal = ScrollController();

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lineHeight = codeLineHeight(widget.fontSize);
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
                  painter: CodeLinePainter(
                    colors: context.colors,
                    lineHeight: lineHeight,
                    currentLine: widget.readOnly
                        ? null
                        : widget.controller.line,
                    issueLines: widget.issueLines,
                    editedLines: widget.editedLines,
                    highlightLines: widget.highlightLines,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: widget.gutterWidth,
                        child: CodeLineNumbers(
                          lines: lines,
                          issueLines: widget.issueLines,
                          highlightLines: widget.highlightLines,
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
          if (!widget.readOnly)
            const SingleActivator(LogicalKeyboardKey.tab): () =>
                widget.controller.insert(codeIndent),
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
            inputFormatters: [
              const IndentFormatter(),
              LengthLimitingTextInputFormatter(maxCodeLength),
            ],
          ),
        ),
      ),
    );
  }
}
