import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/size_class.dart';

/// Two cards of equal height, or stacked on a phone.
class CardRow extends StatelessWidget {
  const CardRow({required this.start, required this.end, super.key});

  static const gap = MettleSpace.s6;

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) {
    if (context.shellLayout == ShellLayout.drawer) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MettleSpace.s4,
        children: [start, end],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          Expanded(child: start),
          Expanded(child: end),
        ],
      ),
    );
  }
}
