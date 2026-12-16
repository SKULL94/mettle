import 'package:flutter/material.dart';

import '../../theme/mettle_colors.dart';
import '../../theme/mettle_space.dart';
import '../../theme/mettle_text.dart';
import 'account_row.dart';
import 'free_plan_card.dart';
import 'mettle_brand.dart';
import 'nav_item.dart';
import 'shell_destination.dart';
import 'shell_state.dart';

class ShellSidebar extends StatelessWidget {
  const ShellSidebar({
    required this.tab,
    required this.state,
    required this.onSelect,
    required this.onAccount,
    this.onSeePlans,
    this.onUpgrade,
    super.key,
  });

  final ShellTab tab;
  final ShellState state;
  final ValueChanged<ShellDestination> onSelect;
  final ValueChanged<AccountAction> onAccount;
  final VoidCallback? onSeePlans;
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.bgSidebar,
        border: Border(
          right: BorderSide(
            color: colors.borderSubtle,
            width: MettleSpace.border,
          ),
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MettleSpace.s4,
                    vertical: MettleSpace.s6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: MettleSpace.s2,
                        ),
                        child: MettleBrand(),
                      ),
                      const SizedBox(height: MettleSpace.s7),
                      for (final destination in shellDestinations) ...[
                        if (destination != shellDestinations.first)
                          const SizedBox(height: MettleSpace.s1),
                        NavItem(
                          icon: destination.icon,
                          label: destination.label,
                          selected: destination.tab == tab,
                          locked:
                              destination.tab == ShellTab.progress &&
                              state.progressLocked,
                          trailing: destination.tab == ShellTab.history
                              ? Text(
                                  '${state.completedInterviews}',
                                  style: context.text.monoSmall,
                                )
                              : null,
                          onTap: () => onSelect(destination),
                        ),
                      ],
                      const SizedBox(height: MettleSpace.s7),
                      const Spacer(),
                      FreePlanCard(
                        state: state,
                        onSeePlans: onSeePlans,
                        onUpgrade: onUpgrade,
                      ),
                      const SizedBox(height: MettleSpace.s7),
                      AccountRow(
                        name: state.name,
                        email: state.email,
                        onSelected: onAccount,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
