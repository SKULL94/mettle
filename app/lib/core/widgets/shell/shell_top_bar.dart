import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import '../../theme/mettle_colors.dart';
import '../../theme/mettle_space.dart';
import '../../theme/size_class.dart';
import 'credit_chip.dart';
import 'free_plan_card.dart';
import 'mettle_brand.dart';
import 'shell_state.dart';

class ShellTopBar extends StatelessWidget implements PreferredSizeWidget {
  const ShellTopBar({required this.state, super.key});

  final ShellState state;

  @override
  Size get preferredSize => const Size.fromHeight(MettleSpace.appBarMedium);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = context.sizeClass.isCompact;
    final height = compact
        ? MettleSpace.appBarCompact
        : MettleSpace.appBarMedium;

    return SafeArea(
      bottom: false,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? MettleSpace.s2 : MettleSpace.s4,
        ),
        decoration: BoxDecoration(
          color: colors.bgSidebar,
          border: Border(
            bottom: BorderSide(
              color: colors.borderSubtle,
              width: MettleSpace.border,
            ),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: AppStrings.shellMenu,
              onPressed: Scaffold.of(context).openDrawer,
              icon: Icon(Icons.menu_rounded, color: colors.textSecondary),
            ),
            const SizedBox(width: MettleSpace.s1),
            const Expanded(child: MettleBrand(compact: true)),
            const SizedBox(width: MettleSpace.s2),
            CreditChip(
              remaining: state.freeRemaining,
              total: state.freeTotal,
              onTap: () => _showPlanSheet(context, state),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showPlanSheet(BuildContext context, ShellState state) {
  final colors = context.colors;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.bgSidebar,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          MettleSpace.s4,
          0,
          MettleSpace.s4,
          MettleSpace.s4,
        ),
        child: FreePlanCard(state: state),
      ),
    ),
  );
}
