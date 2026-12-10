import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/widgets/mettle/segmented_tabs.dart';
import '../../../interview/domain/entities/question.dart';
import '../../../interview/presentation/bloc/interview_state.dart';
import '../../domain/entities/coding_task.dart';
import 'code_editor_card.dart';
import 'coding_draft.dart';
import 'coding_footer.dart';
import 'follow_up_answer.dart';
import 'question_pane.dart';

/// One question. Give it a key per question, so each starts from a clean draft.
class CodingQuestion extends StatefulWidget {
  const CodingQuestion({
    required this.state,
    required this.question,
    required this.task,
    required this.wide,
    required this.keyboardOpen,
    super.key,
  });

  final InterviewState state;
  final Question question;
  final CodingTask task;
  final bool wide;
  final bool keyboardOpen;

  @override
  State<CodingQuestion> createState() => _CodingQuestionState();
}

class _CodingQuestionState extends State<CodingQuestion> {
  late final _draft = CodingDraft(widget.question, widget.task);
  int _tab = 0;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = QuestionPane(
      question: widget.question,
      draft: _draft,
      canEdit: widget.state.canSubmit,
    );
    final answer = widget.question.isFollowUp
        ? FollowUpAnswer(
            state: widget.state,
            draft: _draft,
            compact: !widget.wide,
          )
        : _code();

    if (widget.wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 5, child: question),
          const SizedBox(width: AppDimens.paneGap),
          Expanded(flex: 7, child: answer),
        ],
      );
    }

    return Column(
      children: [
        SegmentedTabs(
          options: [
            const SegmentedOption(label: AppStrings.questionTab),
            SegmentedOption(
              label: widget.question.isFollowUp
                  ? AppStrings.answerTab
                  : AppStrings.codeTab,
            ),
          ],
          selected: _tab,
          onSelected: (index) => setState(() => _tab = index),
        ),
        const SizedBox(height: MettleSpace.s3),
        Expanded(
          child: IndexedStack(
            sizing: StackFit.expand,
            index: _tab,
            children: [question, answer],
          ),
        ),
      ],
    );
  }

  Widget _code() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CodeEditorCard(
            draft: _draft,
            compact: !widget.wide,
            readOnly: !widget.state.canSubmit,
          ),
        ),
        // A phone's keyboard leaves room for the editor or the buttons.
        if (widget.wide || !widget.keyboardOpen) ...[
          const SizedBox(height: MettleSpace.s3),
          CodingFooter(
            state: widget.state,
            draft: _draft,
            label: widget.task.isBug
                ? AppStrings.submitFix
                : AppStrings.submitCode,
            asCode: true,
          ),
        ],
      ],
    );
  }
}
