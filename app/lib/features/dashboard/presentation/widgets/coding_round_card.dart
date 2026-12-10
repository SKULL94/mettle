import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../domain/entities/user_summary.dart';
import '../cubit/interview_setup_cubit.dart';
import 'option_grid.dart';
import 'round_grid.dart';

/// Starts a coding round from the returning user's dashboard.
class CodingRoundCard extends StatelessWidget {
  const CodingRoundCard({
    required this.summary,
    required this.setup,
    required this.starting,
    required this.onStart,
    super.key,
  });

  final UserSummary summary;
  final InterviewSetup setup;
  final bool starting;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final available = summary.codingLevels.contains(setup.level);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            spacing: MettleSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CardTitle(text: AppStrings.roundCoding),
              NewBadge(),
            ],
          ),
          const SizedBox(height: MettleSpace.s1),
          Text(AppStrings.roundCodingBody, style: styles.bodyMedium),
          const SizedBox(height: MettleSpace.s4),
          LevelGrid(
            selected: setup.level,
            onSelected: context.read<InterviewSetupCubit>().setLevel,
            shortYears: context.sizeClass.isCompact,
            checkSelected: !context.sizeClass.isCompact,
          ),
          const SizedBox(height: MettleSpace.s4),
          Wrap(
            spacing: MettleSpace.s4,
            runSpacing: MettleSpace.s3,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PrimaryButton(
                label: AppStrings.startCodingRound,
                trailingIcon: Icons.arrow_forward_rounded,
                fullWidth: context.sizeClass.isCompact,
                busy: starting,
                onPressed: available ? onStart : null,
              ),
              Text(
                available
                    ? '${AppStrings.codingMeta(setup.level.label)}\n'
                          '${AppStrings.codingHint}'
                    : AppStrings.codingLevelMissing,
                style: styles.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
