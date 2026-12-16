import 'package:flutter/material.dart';

import '../../theme/mettle_colors.dart';
import '../../theme/mettle_space.dart';
import '../../theme/mettle_text.dart';
import '../../../features/dashboard/domain/entities/user_summary.dart';

Color bandColor(BuildContext context, ReadinessBand band) {
  final colors = context.colors;
  return switch (band) {
    ReadinessBand.interviewReady => colors.success,
    ReadinessBand.developing => colors.warning,
    ReadinessBand.needsWork => colors.danger,
  };
}

class MetaPill extends StatelessWidget {
  const MetaPill({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: MettleSpace.s3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(MettleSpace.rFull),
        border: Border.all(
          color: colors.borderDefault,
          width: MettleSpace.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: MettleText.sans,
          fontSize: 13,
          height: 18 / 13,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({required this.label, required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(MettleSpace.rFull),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: MettleText.sans,
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
