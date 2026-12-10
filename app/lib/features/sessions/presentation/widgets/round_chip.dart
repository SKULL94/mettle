import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../domain/entities/session_round.dart';

String roundName(SessionRound round) => switch (round) {
  SessionRound.interview => AppStrings.theory,
  SessionRound.coding => AppStrings.coding,
};

class RoundChip extends StatelessWidget {
  const RoundChip({required this.round, this.muted = false, super.key});

  static const _borderAlpha = 0.4;

  final SessionRound round;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (round) {
      _ when muted => colors.textTertiary,
      SessionRound.interview => colors.accentText,
      SessionRound.coding => colors.coding,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s3,
        vertical: MettleSpace.s1,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(MettleSpace.rFull),
        border: Border.all(
          color: muted
              ? colors.borderDefault
              : color.withValues(alpha: _borderAlpha),
        ),
      ),
      child: Text(
        roundName(round),
        style: context.text.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
