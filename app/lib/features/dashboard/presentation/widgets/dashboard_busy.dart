import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/shell/app_scaffold.dart';
import '../../../../core/widgets/shell/shell_destination.dart';
import '../../../../core/widgets/shell/shell_host.dart';
import '../../domain/entities/user_summary.dart';
import 'dashboard_skeleton.dart';

class DashboardBusy extends StatelessWidget {
  const DashboardBusy({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      tab: ShellTab.dashboard,
      state: shellStateFor(const UserSummary.empty()),
      onSelect: (destination) => context.go(destination.path),
      onAccount: (action) => onAccountAction(context, action),
      body: const DashboardSkeleton(),
    );
  }
}
