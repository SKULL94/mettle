import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../interview/domain/entities/question.dart';
import '../../domain/code/bracket_check.dart';
import '../../domain/code/line_diff.dart';
import '../../domain/entities/coding_task.dart';
import 'code_controller.dart';

const _checkDelay = Duration(milliseconds: 500);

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

  final issues = ValueNotifier<List<BracketIssue>>(const []);
  final edited = ValueNotifier<Set<int>>(const {});
  final changeCount = ValueNotifier<int>(0);

  late String _checked;
  Timer? _timer;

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
    _timer = Timer(
      _checkDelay,
      () => issues.value = findBracketIssues(code.text),
    );
  }

  void dispose() {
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
