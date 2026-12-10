import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../interview/domain/entities/question.dart';
import '../../../interview/presentation/widgets/topic_label.dart';
import 'coding_chip.dart';
import 'coding_draft.dart';

class _Headline extends StatelessWidget {
  const _Headline({required this.chips, required this.title, this.body = ''});

  final List<Widget> chips;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: MettleSpace.s2,
            runSpacing: MettleSpace.s2,
            children: chips,
          ),
          const SizedBox(height: MettleSpace.s4),
          Text(title, style: context.text.titleLarge),
          if (body.isNotEmpty) ...[
            const SizedBox(height: MettleSpace.s3),
            Text(body, style: context.text.bodyLarge.copyWith(fontSize: 15)),
          ],
        ],
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({required this.draft, super.key});

  final CodingDraft draft;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final task = draft.task;

    return _Headline(
      title: task.title,
      body: task.description,
      chips: [
        if (task.isBug)
          CodingChip(
            label: AppStrings.findTheBug,
            color: colors.danger,
            border: colors.danger.withValues(alpha: 0.45),
          )
        else
          CodingChip(
            label: AppStrings.writeCode,
            color: colors.accentText,
            border: colors.accentBorder40,
          ),
        CodingChip(label: task.topic),
      ],
    );
  }
}

class FollowUpQuestionCard extends StatelessWidget {
  const FollowUpQuestionCard({
    required this.text,
    required this.reason,
    super.key,
  });

  final String text;
  final FollowUpReason? reason;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _Headline(
      title: text,
      body: AppStrings.followUpHint,
      chips: [
        CodingChip(
          label: AppStrings.followUp,
          color: colors.accent,
          border: colors.accent,
          icon: Icons.subdirectory_arrow_right_rounded,
        ),
        if (reason case final reason?)
          CodingChip(label: followUpReasonLabel(reason)),
      ],
    );
  }
}
