import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/widgets/no_clipboard.dart';

/// A box for an answer in words, which has to be typed and not pasted.
class AnswerField extends StatelessWidget {
  const AnswerField({
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.enabled = true,
    this.lines,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final bool enabled;

  /// Fills the space it is given when null.
  final int? lines;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: noClipboardShortcuts,
      child: TextField(
        controller: controller,
        enabled: enabled,
        minLines: lines,
        maxLines: lines,
        expands: lines == null,
        textAlignVertical: TextAlignVertical.top,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        contextMenuBuilder: (_, _) => const SizedBox.shrink(),
        inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
        decoration: InputDecoration(hintText: hint),
      ),
    );
  }
}
