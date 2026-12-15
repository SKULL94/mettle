import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../interview/domain/entities/question.dart';
import '../../domain/code/bracket_check.dart';
import '../../domain/code/line_diff.dart';
import '../../domain/code/syntax_check.dart' deferred as syntax;
import '../../domain/entities/coding_task.dart';
import 'code_controller.dart';

const _checkDelay = Duration(milliseconds: 500);

/// A problem to show under the editor, with its line counted from 1.
typedef CodeIssue = ({int line, String text});

/// Everything the user has typed for one question.
class CodingDraft {
  CodingDraft(Question question, this.task)
    : original = question.isFollowUp ? task.submittedCode : task.starterCode,
      code = CodeController(
        code: question.isFollowUp ? task.submittedCode : task.starterCode,
      ) {
    _checked = code.text;
    code.addListener(_onCode);
  }

  final CodingTask task;
  final String original;
  final CodeController code;
  final codeFocus = FocusNode();
  final words = TextEditingController();
  final explanation = TextEditingController();

  final issues = ValueNotifier<List<CodeIssue>>(const []);
  final edited = ValueNotifier<Set<int>>(const {});
  final changeCount = ValueNotifier<int>(0);

  late String _checked;
  Timer? _timer;
  bool _disposed = false;

  bool get canSubmitCode =>
      code.text.trim().isNotEmpty && code.text.trim() != original.trim();

  bool get canSubmitWords => words.text.trim().isNotEmpty;

  bool get isChanged => code.text != original;

  List<DiffLine> get diff => diffLines(original, code.text);

  void reset() => code.value = TextEditingValue(
    text: original,
    selection: TextSelection.collapsed(offset: original.length),
  );

  void _onCode() {
    if (code.text == _checked) return;
    _checked = code.text;

    final changes = diff;
    final lines = editedLines(changes);
    if (!setEquals(lines, edited.value)) edited.value = lines;
    changeCount.value = changedLineCount(changes);

    _timer?.cancel();
    _timer = Timer(_checkDelay, _check);
  }

  /// An unmatched bracket confuses the parser, so those are shown first.
  Future<void> _check() async {
    final checked = code.text;
    final brackets = findBracketIssues(checked);
    if (brackets.isNotEmpty) {
      issues.value = [
        for (final it in brackets)
          (
            line: it.line,
            text: AppStrings.unmatchedBracket(it.line, it.bracket),
          ),
      ];
      return;
    }

    issues.value = const [];
    final loaded = await _loadSyntax();
    if (_disposed || code.text != checked) return;
    issues.value = [
      if (loaded)
        for (final it in syntax.findSyntaxIssues(checked))
          (line: it.line, text: AppStrings.syntaxError(it.line, it.message)),
    ];
  }

  /// The parser is large, so it is only downloaded once code is typed.
  /// Without it the editor still checks brackets.
  static Future<bool> _loadSyntax() async {
    try {
      await syntax.loadLibrary();
      return true;
    } on Object {
      return false;
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    code.dispose();
    codeFocus.dispose();
    words.dispose();
    explanation.dispose();
    issues.dispose();
    edited.dispose();
    changeCount.dispose();
  }
}
