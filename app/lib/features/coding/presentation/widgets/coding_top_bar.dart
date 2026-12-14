import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/status_dot.dart';
import '../../../interview/presentation/bloc/interview_state.dart';
import '../../../interview/presentation/widgets/end_session.dart';
import 'coding_chip.dart';

class CodingTopBar extends StatelessWidget {
  const CodingTopBar({required this.state, required this.wide, super.key});

  final InterviewState state;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = Text(
      state.totalQuestions == 0
          ? AppStrings.preparingInterview
          : AppStrings.taskProgress(
              (state.answeredCount + 1).clamp(1, state.totalQuestions),
              state.totalQuestions,
            ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.labelLarge,
    );
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(MettleSpace.rFull),
      child: LinearProgressIndicator(
        value: state.progress,
        minHeight: MettleSpace.s1,
        backgroundColor: colors.borderDefault,
      ),
    );
    final pill = CodingChip(
      label: wide ? AppStrings.codingRoundPill : AppStrings.codingPill,
      color: colors.accentText,
      border: colors.accentBorder28,
      fill: colors.accentTint12,
    );

    if (wide) {
      return Row(
        children: [
          StatusDot(color: colors.accent),
          const SizedBox(width: MettleSpace.s3),
          Expanded(
            child: Wrap(
              spacing: MettleSpace.s4,
              runSpacing: MettleSpace.s2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                label,
                SizedBox(width: AppDimens.indexWidth, child: bar),
                pill,
              ],
            ),
          ),
          SecondaryButton(
            label: AppStrings.endSession,
            size: ButtonSize.medium,
            onPressed: () => confirmEndSession(context),
          ),
        ],
      );
    }

    return Row(
      children: [
        IconButton.outlined(
          onPressed: () => confirmEndSession(context),
          tooltip: AppStrings.endSession,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(MettleSpace.minTouchTarget),
            side: BorderSide(color: colors.borderStrong),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(MettleSpace.rMd),
            ),
          ),
          icon: Icon(Icons.close_rounded, color: colors.textPrimary),
        ),
        const SizedBox(width: MettleSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              const SizedBox(height: MettleSpace.s1),
              bar,
            ],
          ),
        ),
        const SizedBox(width: MettleSpace.s3),
        pill,
      ],
    );
  }
}
