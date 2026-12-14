import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../sessions/domain/entities/session_round.dart';

Color roundColor(BuildContext context, SessionRound round) => switch (round) {
  SessionRound.interview => context.colors.accent,
  SessionRound.coding => context.colors.coding,
};

/// A dot for Theory and a square for Coding, so colour is not the only cue.
class RoundMarker extends StatelessWidget {
  const RoundMarker({required this.round, super.key});

  static const _size = 10.0;
  static const _corner = 2.0;

  final SessionRound round;

  @override
  Widget build(BuildContext context) {
    final isCoding = round == SessionRound.coding;

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: roundColor(context, round),
        borderRadius: BorderRadius.circular(isCoding ? _corner : _size / 2),
      ),
    );
  }
}
