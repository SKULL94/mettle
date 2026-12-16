import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import '../../theme/mettle_colors.dart';
import '../../theme/mettle_space.dart';
import '../mettle/focus_ring.dart';
import '../mettle_mark.dart';
import 'account_row.dart';
import 'shell_destination.dart';
import 'shell_state.dart';

/// The sidebar as icons, for windows too narrow for the full one.
class ShellRail extends StatelessWidget {
  const ShellRail({
    required this.tab,
    required this.state,
    required this.onSelect,
    required this.onAccount,
    this.onSeePlans,
    super.key,
  });

  final ShellTab tab;
  final ShellState state;
  final ValueChanged<ShellDestination> onSelect;
  final ValueChanged<AccountAction> onAccount;
  final VoidCallback? onSeePlans;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: MettleSpace.railWidth,
      decoration: BoxDecoration(
        color: colors.bgSidebar,
        border: Border(right: BorderSide(color: colors.borderSubtle)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: MettleSpace.s6),
          child: Column(
            children: [
              const ExcludeSemantics(child: MettleMark(size: 36)),
              const SizedBox(height: MettleSpace.s7),
              for (final destination in shellDestinations)
                Padding(
                  padding: const EdgeInsets.only(bottom: MettleSpace.s1),
                  child: _RailItem(
                    icon:
                        destination.tab == ShellTab.progress &&
                            state.progressLocked
                        ? Icons.lock_outline_rounded
                        : destination.icon,
                    label: destination.label,
                    selected: destination.tab == tab,
                    onTap: () => onSelect(destination),
                  ),
                ),
              const Spacer(),
              if (onSeePlans case final onTap?)
                _RailItem(
                  icon: Icons.confirmation_number_outlined,
                  label: AppStrings.planRemaining(
                    state.freeRemaining,
                    state.freeTotal,
                  ),
                  onTap: onTap,
                ),
              const SizedBox(height: MettleSpace.s1),
              AccountMenuButton(onSelected: onAccount),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected,
  });

  static const _radius = 10.0;

  final IconData icon;
  final String label;
  final bool? selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = selected ?? false;

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: FocusRing(
        radius: _radius,
        selected: selected,
        semanticLabel: label,
        onTap: onTap,
        builder: (context, hovered, pressed) => Container(
          width: MettleSpace.minTouchTarget,
          height: MettleSpace.minTouchTarget,
          decoration: BoxDecoration(
            color: active || hovered ? colors.surfaceRaised : null,
            borderRadius: BorderRadius.circular(_radius),
          ),
          child: Icon(
            icon,
            size: MettleSpace.iconInfo,
            color: active ? colors.textPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
