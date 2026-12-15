import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../domain/code/code_token.dart';
import '../../domain/code/dart_tokenizer.dart';
import 'code_colors.dart';
import 'code_typing_formatter.dart';

class CodeController extends TextEditingController {
  CodeController({String code = ''})
    : super.fromValue(
        TextEditingValue(
          text: code,
          selection: TextSelection.collapsed(offset: code.length),
        ),
      );

  String? _tokenized;
  List<CodeToken> _tokens = const [];

  int get lineCount => '\n'.allMatches(text).length + 1;

  /// Counted in characters, with anything outside ASCII taken as two wide.
  int get longestLine {
    var longest = 0;
    var current = 0;
    for (final unit in text.codeUnits) {
      current = unit == 0x0A ? 0 : current + (unit > 0x7F ? 2 : 1);
      if (current > longest) longest = current;
    }
    return longest;
  }

  /// The cursor's line, counted from 1.
  int get line => '\n'.allMatches(_beforeCursor).length + 1;

  /// The cursor's column, counted from 1.
  int get column => _beforeCursor.length - _beforeCursor.lastIndexOf('\n');

  String get _beforeCursor =>
      text.substring(0, selection.extentOffset.clamp(0, text.length));

  /// Inserts [symbol] as if it came from the keyboard.
  void type(String symbol) {
    final before = value;
    insert(symbol);
    value = const CodeTypingFormatter().formatEditUpdate(before, value);
  }

  void insert(String value) {
    final range = selection.isValid
        ? selection
        : TextSelection.collapsed(offset: text.length);

    this.value = TextEditingValue(
      text: text.replaceRange(range.start, range.end, value),
      selection: TextSelection.collapsed(offset: range.start + value.length),
    );
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => highlight(text, context.colors, style);

  TextSpan highlight(String code, MettleColors colors, TextStyle? style) {
    if (_tokenized != code) {
      _tokens = tokenizeDart(code);
      _tokenized = code;
    }

    return TextSpan(
      style: style,
      children: [
        for (final token in _tokens)
          TextSpan(
            text: code.substring(token.start, token.end),
            style: codeTokenStyle(token.kind, colors),
          ),
      ],
    );
  }
}
