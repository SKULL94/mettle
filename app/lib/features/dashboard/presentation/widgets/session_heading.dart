import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../domain/entities/user_summary.dart';
import 'level_selector.dart';

/// The title and level picker above the round cards.
class SessionHeading extends StatelessWidget {
  const SessionHeading({
    required this.summary,
    required this.greetingName,
    required this.level,
    required this.onLevel,
    super.key,
  });

  final UserSummary summary;
  final String greetingName;
  final Level level;
  final ValueChanged<Level> onLevel;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final exhausted = summary.isExhausted;

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(
          header: true,
          child: Text(
            exhausted
                ? AppStrings.limitHeadline(greetingName, summary.freeTotal)
                : DashboardStrings.sessionTitle,
            style: styles.titleLarge,
          ),
        ),
        Text(
          exhausted ? AppStrings.limitSubtitle : DashboardStrings.sessionBody,
          style: styles.bodyMedium.copyWith(color: context.colors.textTertiary),
        ),
      ],
    );

    if (context.shellLayout == ShellLayout.drawer) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: MettleSpace.s4,
        children: [
          title,
          LevelSelector(selected: level, onSelected: onLevel, expand: true),
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: MettleSpace.s4,
      runSpacing: MettleSpace.s4,
      children: [
        title,
        LevelSelector(selected: level, onSelected: onLevel),
      ],
    );
  }
}
