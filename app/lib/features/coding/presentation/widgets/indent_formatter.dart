import 'package:flutter/services.dart';

/// Starts a new line with the same indentation as the one it came from.
class IndentFormatter extends TextInputFormatter {
  const IndentFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final selection = oldValue.selection;
    if (!selection.isValid) return newValue;

    final before = oldValue.text.substring(0, selection.start);
    final after = oldValue.text.substring(selection.end);
    if (newValue.text != '$before\n$after') return newValue;

    final line = before.substring(before.lastIndexOf('\n') + 1);
    final indent = line.substring(0, line.length - line.trimLeft().length);

    return TextEditingValue(
      text: '$before\n$indent$after',
      selection: TextSelection.collapsed(
        offset: before.length + 1 + indent.length,
      ),
    );
  }
}
