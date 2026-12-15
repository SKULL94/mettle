import 'package:flutter/services.dart';

import '../../domain/code/bracket_check.dart';
import '../../domain/code/code_token.dart';
import '../../domain/code/dart_tokenizer.dart';

const codeIndent = '  ';

const _closers = <String, String>{'(': ')', '[': ']', '{': '}'};
const _quotes = <String>{"'", '"'};

final _blank = RegExp(r'^ +$');
final _leadingSpaces = RegExp('^ +');
final _canPairBefore = RegExp(r'^($|[\s)\]},;:.])');
final _wordOrQuote = RegExp(r'''[\w$'"]$''');

/// Indents new lines and pairs brackets and quotes, like a code editor.
class CodeTypingFormatter extends TextInputFormatter {
  const CodeTypingFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final selection = oldValue.selection;
    if (!selection.isValid) return newValue;

    final text = oldValue.text;
    final before = text.substring(0, selection.start);
    final selected = text.substring(selection.start, selection.end);
    final after = text.substring(selection.end);

    if (selected.isEmpty &&
        before.isNotEmpty &&
        newValue.text == before.substring(0, before.length - 1) + after) {
      return _backspace(before, after) ?? newValue;
    }

    final typedEnd = before.length + 1;
    if (newValue.text.length != typedEnd + after.length) return newValue;
    final typed = newValue.text[before.length];
    if (newValue.text != '$before$typed$after') return newValue;

    if (typed == '\n') return _newLine(before, after);
    if (selected.isNotEmpty) {
      return _wrap(before, selected, after, typed) ?? newValue;
    }
    if (_quotes.contains(typed)) {
      return _quote(before, after, typed) ?? newValue;
    }
    if (_closers.containsKey(typed)) {
      return _open(before, after, typed) ?? newValue;
    }
    if (_closers.containsValue(typed)) {
      return _close(before, after, typed) ?? newValue;
    }
    return newValue;
  }

  TextEditingValue _newLine(String before, String after) {
    final line = _lastLine(before);
    final indent = line.substring(0, line.length - line.trimLeft().length);
    final code = line.trimRight();
    final closer = code.isEmpty || _inStringOrComment(before)
        ? null
        : _closers[code[code.length - 1]];
    if (closer == null) return _value('$before\n$indent', after);

    final rest = after.replaceFirst(_leadingSpaces, '');
    return _value(
      '$before\n$indent$codeIndent',
      rest.startsWith(closer) ? '\n$indent$rest' : rest,
    );
  }

  TextEditingValue? _wrap(
    String before,
    String selected,
    String after,
    String typed,
  ) {
    final closer = _quotes.contains(typed) ? typed : _closers[typed];
    if (closer == null) return null;

    final start = before.length + 1;
    return TextEditingValue(
      text: '$before$typed$selected$closer$after',
      selection: TextSelection(
        baseOffset: start,
        extentOffset: start + selected.length,
      ),
    );
  }

  TextEditingValue? _quote(String before, String after, String quote) {
    if (_inStringOrComment(before)) {
      final closes =
          after.startsWith(quote) &&
          !before.endsWith(r'\') &&
          !_inStringOrComment('$before$quote');
      return closes ? _value('$before$quote', after.substring(1)) : null;
    }
    if (_wordOrQuote.hasMatch(before) || !_canPairBefore.hasMatch(after)) {
      return null;
    }
    return _value('$before$quote', '$quote$after');
  }

  TextEditingValue? _open(String before, String after, String opener) {
    final closer = _closers[opener]!;
    if (_inStringOrComment(before)) {
      final interpolates = opener == '{' && before.endsWith(r'$');
      return interpolates && !after.startsWith(closer)
          ? _value('$before$opener', '$closer$after')
          : null;
    }
    if (!_canPairBefore.hasMatch(after) ||
        _isUnmatched(before + after, closer)) {
      return null;
    }
    return _value('$before$opener', '$closer$after');
  }

  TextEditingValue? _close(String before, String after, String closer) {
    final inString = _inStringOrComment(before);
    final isBalanced = !_isUnmatched(before + after, _openerOf(closer));
    if (isBalanced &&
        after.startsWith(closer) &&
        (!inString || closer == '}')) {
      return _value('$before$closer', after.substring(1));
    }

    final line = _lastLine(before);
    if (inString || line.trim().isNotEmpty) return null;
    final above = before.substring(0, before.length - line.length);

    // The bracket is already there on a line below, so move to it.
    final rest = after.trimLeft();
    final gap = after.substring(0, after.length - rest.length);
    if (isBalanced && rest.startsWith(closer) && gap.contains('\n')) {
      return _value('$above${_lastLine(gap)}$closer', rest.substring(1));
    }

    final indent = _openingIndent(before, closer);
    return indent == null ? null : _value('$above$indent$closer', after);
  }

  TextEditingValue? _backspace(String before, String after) {
    final removed = before[before.length - 1];
    final closer = _quotes.contains(removed) ? removed : _closers[removed];
    if (closer != null) {
      final isPair =
          after.startsWith(closer) && !_isUnmatched(before + after, removed);
      return isPair
          ? _value(before.substring(0, before.length - 1), after.substring(1))
          : null;
    }

    final line = _lastLine(before);
    if (!_blank.hasMatch(line) || line.length.isOdd) return null;
    return _value(
      before.substring(0, before.length - codeIndent.length),
      after,
    );
  }

  /// The indentation of the line whose bracket [closer] would close.
  static String? _openingIndent(String before, String closer) {
    final opener = _openerOf(closer);
    final open = findBracketIssues(
      before,
    ).where((issue) => issue.bracket == opener).lastOrNull;
    if (open == null) return null;

    final line = before.split('\n')[open.line - 1];
    return line.substring(0, line.length - line.trimLeft().length);
  }

  static String _openerOf(String closer) =>
      _closers.entries.firstWhere((pair) => pair.value == closer).key;

  static bool _isUnmatched(String code, String bracket) =>
      findBracketIssues(code).any((issue) => issue.bracket == bracket);

  /// An unfinished string or comment also swallows the extra space.
  static bool _inStringOrComment(String before) {
    final kind = tokenizeDart('$before ').last.kind;
    return kind == CodeTokenKind.string || kind == CodeTokenKind.comment;
  }

  static String _lastLine(String text) =>
      text.substring(text.lastIndexOf('\n') + 1);

  static TextEditingValue _value(String before, String after) =>
      TextEditingValue(
        text: '$before$after',
        selection: TextSelection.collapsed(offset: before.length),
      );
}
