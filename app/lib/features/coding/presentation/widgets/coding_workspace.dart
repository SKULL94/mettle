import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../interview/presentation/bloc/interview_state.dart';
import '../../../interview/presentation/widgets/interview_workspace.dart';
import '../../../interview/presentation/widgets/question_card.dart';
import 'coding_question.dart';
import 'coding_top_bar.dart';
import 'question_headline.dart';

class CodingWorkspace extends StatelessWidget {
  const CodingWorkspace({required this.state, super.key});

  final InterviewState state;

  @override
  Widget build(BuildContext context) {
    final wide = context.isWideWindow;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final gap = wide ? MettleSpace.s6 : MettleSpace.s4;
    final question = state.current;
    final task = question?.task;

    return Scaffold(
      backgroundColor: context.colors.bgPage,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(gap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CodingTopBar(state: state, wide: wide),
              SizedBox(height: gap),
              Expanded(
                child: question == null || task == null
                    ? _Waiting(state: state)
                    : CodingQuestion(
                        key: ValueKey(question.id),
                        state: state,
                        question: question,
                        task: task,
                        wide: wide,
                        keyboardOpen: keyboardOpen,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.state});

  final InterviewState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        if (state.isFollowUp && state.streamingText.isNotEmpty)
          FollowUpQuestionCard(
            text: state.streamingText,
            reason: state.pendingReason,
          )
        else
          const QuestionCardSkeleton(),
        const SizedBox(height: MettleSpace.s4),
        if (state.error case final error?)
          InlineError(message: error)
        else if (state.status == InterviewStatus.connecting)
          const StatusLine(label: AppStrings.preparingInterview),
      ],
    );
  }
}
