import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/segmented_tabs.dart';
import '../../../interview/presentation/bloc/interview_state.dart';
import 'answer_field.dart';
import 'code_editor.dart';
import 'code_editor_card.dart';
import 'coding_draft.dart';
import 'coding_footer.dart';

class FollowUpAnswer extends StatefulWidget {
  const FollowUpAnswer({
    required this.state,
    required this.draft,
    required this.compact,
    super.key,
  });

  final InterviewState state;
  final CodingDraft draft;
  final bool compact;

  @override
  State<FollowUpAnswer> createState() => _FollowUpAnswerState();
}

class _FollowUpAnswerState extends State<FollowUpAnswer> {
  static const _switchWidth = 180.0;

  bool _asCode = false;

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.state.canSubmit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(AppStrings.answerPane, style: context.text.cardTitle),
            ),
            SizedBox(
              width: _switchWidth,
              child: SegmentedTabs(
                options: const [
                  SegmentedOption(label: AppStrings.textTab),
                  SegmentedOption(label: AppStrings.codeTab),
                ],
                selected: _asCode ? 1 : 0,
                onSelected: (index) => setState(() => _asCode = index == 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: MettleSpace.s3),
        Expanded(
          child: IndexedStack(
            sizing: StackFit.expand,
            index: _asCode ? 1 : 0,
            children: [
              AnswerField(
                controller: widget.draft.words,
                hint: AppStrings.answerHint,
                maxLength: maxCodeLength,
                enabled: canEdit,
              ),
              CodeEditorCard(
                draft: widget.draft,
                compact: widget.compact,
                readOnly: !canEdit,
                isFollowUp: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: MettleSpace.s3),
        CodingFooter(
          state: widget.state,
          draft: widget.draft,
          label: AppStrings.submit,
          asCode: _asCode,
        ),
      ],
    );
  }
}
