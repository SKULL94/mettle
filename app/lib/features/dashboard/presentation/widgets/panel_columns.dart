import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';

/// Two columns side by side, or stacked once either would be too narrow.
class PanelColumns extends StatelessWidget {
  const PanelColumns({
    required this.start,
    required this.end,
    this.startMinWidth = 460,
    this.alignment = CrossAxisAlignment.start,
    super.key,
  });

  static const _endMinWidth = 340.0;
  static const _gap = MettleSpace.s8;

  final Widget start;
  final Widget end;
  final double startMinWidth;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final spare = constraints.maxWidth - startMinWidth - _endMinWidth - _gap;
      if (spare < 0) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MettleSpace.s6,
          children: [start, end],
        );
      }

      return Row(
        crossAxisAlignment: alignment,
        spacing: _gap,
        children: [
          Expanded(child: start),
          SizedBox(width: _endMinWidth + spare / 2, child: end),
        ],
      );
    },
  );
}
