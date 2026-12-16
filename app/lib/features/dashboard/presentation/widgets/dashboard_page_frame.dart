import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/size_class.dart';
import 'card_row.dart';

/// Lays out the dashboard's sections, and tells them the room inside a card.
class DashboardPageFrame extends StatelessWidget {
  const DashboardPageFrame({required this.builder, super.key});

  final List<Widget> Function(BuildContext context, double cardWidth) builder;

  @override
  Widget build(BuildContext context) {
    final layout = context.shellLayout;
    final padding = switch (layout) {
      ShellLayout.drawer => const EdgeInsets.fromLTRB(16, 20, 16, 32),
      ShellLayout.rail => const EdgeInsets.fromLTRB(24, 32, 24, 48),
      ShellLayout.sidebar => const EdgeInsets.fromLTRB(40, 32, 40, 48),
    };

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final content = min(
            constraints.maxWidth - padding.horizontal,
            MettleSpace.contentMaxWidth,
          );
          final card = layout == ShellLayout.drawer
              ? content
              : (content - CardRow.gap) / 2;
          final borders = 2 * (context.cardPadding + MettleSpace.border);

          return SingleChildScrollView(
            padding: padding,
            child: Center(
              child: SizedBox(
                width: content,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: MettleSpace.s7,
                  children: builder(context, card - borders),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
