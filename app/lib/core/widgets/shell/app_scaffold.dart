import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import '../../theme/mettle_colors.dart';
import '../../theme/mettle_space.dart';
import '../../theme/size_class.dart';
import '../mettle_snack_bar.dart';
import 'account_row.dart';
import 'shell_destination.dart';
import 'shell_rail.dart';
import 'shell_sidebar.dart';
import 'shell_state.dart';
import 'shell_top_bar.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.tab,
    required this.state,
    required this.body,
    required this.onSelect,
    required this.onAccount,
    this.onSeePlans,
    this.onUpgrade,
    super.key,
  });

  static const _drawerWidth = 280.0;

  final ShellTab tab;
  final ShellState state;
  final Widget body;
  final ValueChanged<ShellDestination> onSelect;
  final ValueChanged<AccountAction> onAccount;
  final VoidCallback? onSeePlans;
  final VoidCallback? onUpgrade;

  void _select(BuildContext context, ShellDestination destination) {
    if (destination.tab == ShellTab.progress && state.progressLocked) {
      showMettleSnackBar(context, AppStrings.shellProgressLocked);
      return;
    }
    onSelect(destination);
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.shellLayout;
    final background = context.colors.bgPage;

    if (layout == ShellLayout.drawer) {
      return Scaffold(
        backgroundColor: background,
        appBar: ShellTopBar(state: state),
        drawer: Drawer(
          width: _drawerWidth,
          backgroundColor: context.colors.bgSidebar,
          shape: const RoundedRectangleBorder(),
          child: Builder(
            builder: (drawerContext) => _sidebar(
              context,
              beforeLeaving: Scaffold.of(drawerContext).closeDrawer,
            ),
          ),
        ),
        body: body,
      );
    }

    return Scaffold(
      backgroundColor: background,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (layout == ShellLayout.sidebar)
            SizedBox(width: MettleSpace.sidebarWidth, child: _sidebar(context))
          else
            ShellRail(
              tab: tab,
              state: state,
              onSelect: (destination) => _select(context, destination),
              onAccount: onAccount,
              onSeePlans: onSeePlans,
            ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _sidebar(BuildContext context, {VoidCallback? beforeLeaving}) {
    VoidCallback? leaving(VoidCallback? action) => action == null
        ? null
        : () {
            beforeLeaving?.call();
            action();
          };

    return ShellSidebar(
      tab: tab,
      state: state,
      onSelect: (destination) {
        beforeLeaving?.call();
        _select(context, destination);
      },
      onAccount: (action) {
        beforeLeaving?.call();
        onAccount(action);
      },
      onSeePlans: leaving(onSeePlans),
      onUpgrade: leaving(onUpgrade),
    );
  }
}
