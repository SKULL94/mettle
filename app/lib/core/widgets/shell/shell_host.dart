import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../features/auth/domain/repositories/auth_repository.dart';
import '../../../features/dashboard/domain/entities/readiness.dart';
import '../../../features/dashboard/domain/entities/user_summary.dart';
import '../../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../../features/dashboard/presentation/cubit/dashboard_state.dart';
import '../../../features/dashboard/presentation/cubit/readiness_cubit.dart';
import '../../../features/pro/presentation/pages/pro_page.dart';
import '../../../features/progress/presentation/cubit/progress_cubit.dart';
import '../../constants/app_strings.dart';
import '../../di/injection.dart';
import '../../router/app_routes.dart';
import 'account_row.dart';
import 'app_scaffold.dart';
import 'shell_destination.dart';
import 'shell_state.dart';

class ShellHost extends StatelessWidget {
  const ShellHost({required this.tab, required this.child, super.key});

  final ShellTab tab;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<DashboardCubit>()..load()),
        BlocProvider.value(value: sl<ReadinessCubit>()..load()),
      ],
      child: _Host(tab: tab, child: child),
    );
  }
}

class _Host extends StatelessWidget {
  const _Host({required this.tab, required this.child});

  final ShellTab tab;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final readiness = context.watch<ReadinessCubit>().state.readiness;

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final summary = switch (state) {
          DashboardLoaded(:final summary) => summary,
          _ => const UserSummary.empty(),
        };

        return AppScaffold(
          tab: tab,
          state: shellStateFor(summary, readiness),
          onSelect: (destination) => context.go(destination.path),
          onAccount: (action) => onAccountAction(context, action),
          onSeePlans: () => openPro(context),
          onUpgrade: () => openPro(context),
          body: child,
        );
      },
    );
  }
}

ShellState shellStateFor(UserSummary summary, [Readiness? readiness]) {
  final user = sl<AuthRepository>().currentUser;
  final name = user?.displayName;

  return ShellState(
    name: switch (true) {
      _ when name != null && name.isNotEmpty => name,
      _ when summary.firstName.isNotEmpty => summary.firstName,
      _ => AppStrings.accountFallback,
    },
    email: user?.email ?? AppStrings.signedOut,
    freeRemaining: summary.freeRemaining,
    freeTotal: summary.freeTotal,
    bonusCredits: summary.bonusCredits,
    completedInterviews: summary.completedInterviews,
    verdictUnlocked: readiness?.stage == ReadinessStage.verdict,
    sessionsToVerdict: readiness?.sessionsToVerdict,
  );
}

Future<void> onAccountAction(BuildContext context, AccountAction action) async {
  final router = GoRouter.of(context);

  switch (action) {
    case AccountAction.settings:
      await router.pushNamed<void>(AppRoutes.settingsName);
    case AccountAction.billing:
      await router.pushNamed<void>(AppRoutes.proName);
    case AccountAction.signOut:
      await sl<AuthRepository>().signOut();
      sl<DashboardCubit>().reset();
      sl<ReadinessCubit>().reset();
      sl<ProgressCubit>().reset();
      router.go(AppRoutes.signIn);
  }
}
