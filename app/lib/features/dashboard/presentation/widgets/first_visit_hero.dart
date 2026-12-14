import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../domain/entities/user_summary.dart';
import '../cubit/interview_setup_cubit.dart';
import 'option_grid.dart';
import 'round_grid.dart';

class FirstVisitHero extends StatelessWidget {
  const FirstVisitHero({
    required this.summary,
    required this.setup,
    required this.firstInterviewFree,
    required this.starting,
    required this.onStart,
    required this.onTopic,
    super.key,
  });

  static const subtitleMaxWidth = 640.0;

  final UserSummary summary;
  final InterviewSetup setup;
  final bool firstInterviewFree;
  final bool starting;
  final VoidCallback onStart;
  final VoidCallback onTopic;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final compact = context.sizeClass.isCompact;
    final cubit = context.read<InterviewSetupCubit>();

    final coding = summary.offersCoding && setup.round == SessionRound.coding;
    final available = !coding || summary.codingLevels.contains(setup.level);
    final button = _StartButton(
      label: coding ? AppStrings.startCodingRound : AppStrings.heroStart,
      starting: starting,
      onStart: available ? onStart : null,
    );
    final meta = switch (coding) {
      false => (AppStrings.heroMeta(setup.level.label), AppStrings.heroHint),
      true when available => (
        AppStrings.codingMeta(setup.level.label),
        AppStrings.codingHint,
      ),
      true => (setup.level.label, AppStrings.codingLevelMissing),
    };

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (firstInterviewFree) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: _FreeBadge(compact: compact),
          ),
          const SizedBox(height: MettleSpace.s3),
        ],
        Text(AppStrings.dashWelcome, style: styles.display),
        const SizedBox(height: MettleSpace.s2),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: subtitleMaxWidth),
            child: Text(AppStrings.dashSubtitle, style: styles.bodyLarge),
          ),
        ),
        SizedBox(height: compact ? MettleSpace.s5 : MettleSpace.s7),
        if (summary.offersCoding) ...[
          Text(AppStrings.roundLabel, style: styles.labelMedium),
          const SizedBox(height: MettleSpace.s3),
          RoundGrid(selected: setup.round, onSelected: cubit.setRound),
          SizedBox(height: compact ? MettleSpace.s5 : MettleSpace.s6),
        ],
        Text(AppStrings.startLevelLabel, style: styles.labelMedium),
        const SizedBox(height: MettleSpace.s3),
        LevelGrid(
          selected: setup.level,
          onSelected: cubit.setLevel,
          shortYears: compact,
          checkSelected: !compact,
        ),
        SizedBox(height: compact ? MettleSpace.s5 : MettleSpace.s6),
        if (compact) ...[
          button,
          const SizedBox(height: MettleSpace.s3),
          _Meta(title: meta.$1, hint: meta.$2, centered: true),
          if (!coding) ...[
            const SizedBox(height: MettleSpace.s2),
            Center(
              child: TextLink(
                label: AppStrings.heroTopicLink,
                large: true,
                onTap: onTopic,
              ),
            ),
          ],
        ] else ...[
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: MettleSpace.s6,
            runSpacing: MettleSpace.s4,
            children: [
              button,
              _Meta(title: meta.$1, hint: meta.$2, centered: false),
            ],
          ),
          if (!coding) ...[
            const SizedBox(height: MettleSpace.s5),
            Align(
              alignment: Alignment.centerLeft,
              child: TextLink(
                label: AppStrings.heroTopicLink,
                large: true,
                onTap: onTopic,
              ),
            ),
          ],
        ],
      ],
    );

    if (compact) return content;

    return SurfaceCard(
      padding: const EdgeInsets.all(MettleSpace.s10),
      child: content,
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({
    required this.label,
    required this.starting,
    required this.onStart,
  });

  final String label;
  final bool starting;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: label,
      size: ButtonSize.hero,
      trailingIcon: Icons.arrow_forward_rounded,
      fullWidth: context.sizeClass.isCompact,
      busy: starting,
      onPressed: onStart,
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.title,
    required this.hint,
    required this.centered,
  });

  final String title;
  final String hint;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final align = centered ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, textAlign: align, style: styles.labelMedium),
        const SizedBox(height: MettleSpace.s1),
        Text(hint, textAlign: align, style: styles.bodySmall),
      ],
    );
  }
}

class _FreeBadge extends StatelessWidget {
  const _FreeBadge({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s3,
        vertical: MettleSpace.s1,
      ),
      decoration: BoxDecoration(
        color: colors.accentTint14,
        borderRadius: BorderRadius.circular(MettleSpace.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_rounded,
            size: MettleSpace.iconCheck,
            color: colors.accentText,
          ),
          const SizedBox(width: MettleSpace.s1),
          Flexible(
            child: Text(
              compact
                  ? AppStrings.firstFreeBadgeShort
                  : AppStrings.firstFreeBadge,
              style: context.text.labelMedium.copyWith(
                color: colors.accentText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
