import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../interview/domain/entities/question.dart';
import 'answer_field.dart';
import 'coding_draft.dart';
import 'question_headline.dart';
import 'submitted_code_card.dart';

class QuestionPane extends StatelessWidget {
  const QuestionPane({
    required this.question,
    required this.draft,
    required this.canEdit,
    super.key,
  });

  final Question question;
  final CodingDraft draft;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final task = draft.task;
    final cards = question.isFollowUp
        ? [
            FollowUpQuestionCard(text: question.text, reason: question.reason),
            SubmittedCodeCard(
              code: task.submittedCode,
              highlight: task.highlight,
            ),
          ]
        : [
            TaskCard(draft: draft),
            if (task.errorMessage.isNotEmpty) _ErrorCard(task.errorMessage),
            if (task.alreadyInProject.isNotEmpty)
              _ProjectCard(task.alreadyInProject),
            if (task.isBug)
              _ExplanationCard(draft: draft, canEdit: canEdit)
            else
              const _ScoringCard(),
          ];

    return ListView.separated(
      itemCount: cards.length,
      separatorBuilder: (_, _) => const SizedBox(height: MettleSpace.s4),
      itemBuilder: (_, index) => cards[index],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.heading, required this.child});

  final String heading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading, style: context.text.overline),
          const SizedBox(height: MettleSpace.s3),
          child,
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _Section(
      heading: AppStrings.whatUserSees,
      child: Container(
        padding: const EdgeInsets.all(MettleSpace.s4),
        decoration: BoxDecoration(
          color: colors.bgPage,
          borderRadius: BorderRadius.circular(MettleSpace.rMd),
          border: Border.all(color: colors.borderDefault),
        ),
        child: Text(
          message,
          style: context.text.monoSmall.copyWith(
            fontSize: 13,
            height: 1.5,
            color: colors.danger,
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return _Section(
      heading: AppStrings.alreadyInProject,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: MettleSpace.s2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: context.text.bodyMedium),
                  Expanded(child: Text(item, style: context.text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ScoringCard extends StatelessWidget {
  const _ScoringCard();

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.howScored, style: context.text.labelMedium),
          const SizedBox(height: MettleSpace.s1),
          Text(AppStrings.howScoredBody, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({required this.draft, required this.canEdit});

  static const _maxLength = 1000;

  final CodingDraft draft;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: MettleSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(AppStrings.whatWasWrong, style: context.text.labelMedium),
              Text(AppStrings.oneOrTwoLines, style: context.text.caption),
            ],
          ),
          const SizedBox(height: MettleSpace.s3),
          AnswerField(
            controller: draft.explanation,
            hint: AppStrings.answerHint,
            maxLength: _maxLength,
            enabled: canEdit,
            lines: 3,
          ),
          const SizedBox(height: MettleSpace.s2),
          Text(AppStrings.whatWasWrongHelp, style: context.text.caption),
        ],
      ),
    );
  }
}
