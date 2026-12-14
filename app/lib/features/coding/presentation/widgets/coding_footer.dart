import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../interview/presentation/bloc/interview_bloc.dart';
import '../../../interview/presentation/bloc/interview_event.dart';
import '../../../interview/presentation/bloc/interview_state.dart';
import '../../../interview/presentation/widgets/interview_workspace.dart';
import 'coding_draft.dart';

class CodingFooter extends StatelessWidget {
  const CodingFooter({
    required this.state,
    required this.draft,
    required this.label,
    required this.asCode,
    super.key,
  });

  final InterviewState state;
  final CodingDraft draft;
  final String label;
  final bool asCode;

  void _submit(BuildContext context) {
    context.read<InterviewBloc>().add(
      asCode
          ? AnswerSubmitted(
              draft.code.text,
              explanation: draft.explanation.text,
              isCode: true,
            )
          : AnswerSubmitted(draft.words.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scoring = state.status == InterviewStatus.submitting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.error case final error?) ...[
          InlineError(message: error),
          const SizedBox(height: MettleSpace.s2),
        ],
        if (scoring) ...[
          const StatusLine(label: AppStrings.grading),
          const SizedBox(height: MettleSpace.s2),
        ],
        Row(
          children: [
            TextButton(
              onPressed: state.canSubmit
                  ? () => context.read<InterviewBloc>().add(
                      const QuestionSkipped(),
                    )
                  : null,
              child: const Text(AppStrings.skip),
            ),
            const SizedBox(width: MettleSpace.s2),
            Expanded(
              child: ListenableBuilder(
                listenable: asCode ? draft.code : draft.words,
                builder: (context, _) {
                  final ready = asCode
                      ? draft.canSubmitCode
                      : draft.canSubmitWords;
                  return PrimaryButton(
                    label: label,
                    fullWidth: true,
                    busy: scoring,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: state.canSubmit && ready
                        ? () => _submit(context)
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
