import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/shell/app_scaffold.dart';
import '../../../../core/widgets/shell/shell_destination.dart';
import '../../../../core/widgets/shell/shell_host.dart';
import '../../../pro/presentation/pages/pro_page.dart';
import '../../domain/entities/interview_setup.dart';
import '../../domain/entities/user_summary.dart';
import '../cubit/quick_start_cubit.dart';
import '../cubit/quick_start_state.dart';
import '../cubit/readiness_cubit.dart';
import '../cubit/readiness_state.dart';
import 'dashboard_body.dart';

class DashboardContent extends StatelessWidget {
  const DashboardContent({
    required this.summary,
    required this.greetingName,
    super.key,
  });

  final UserSummary summary;
  final String? greetingName;

  @override
  Widget build(BuildContext context) {
    final starting = context.select<QuickStartCubit, bool>(
      (cubit) => cubit.state is QuickStartStarting,
    );

    return BlocBuilder<ReadinessCubit, ReadinessState>(
      builder: (context, state) => AppScaffold(
        tab: ShellTab.dashboard,
        state: shellStateFor(summary, state.readiness),
        onSelect: (destination) => context.go(destination.path),
        onAccount: (action) => onAccountAction(context, action),
        onSeePlans: () => openPro(context),
        onUpgrade: () => openPro(context),
        body: DashboardBody(
          summary: summary,
          state: state,
          greetingName: greetingName ?? '',
          starting: starting,
          onLevel: context.read<ReadinessCubit>().setLevel,
          onRetry: context.read<ReadinessCubit>().load,
          onStartTheory: (topicId) => _toBrief(context, state.level, topicId),
          onStartCoding: () =>
              context.read<QuickStartCubit>().startCoding(state.level),
          onOpenSession: (id) => context.pushNamed(
            AppRoutes.scorecardName,
            pathParameters: {AppRoutes.idParam: id},
          ),
          onHistory: () => context.go(AppRoutes.history),
          onProgress: () => context.go(AppRoutes.progress),
          onPlans: () => openPro(context),
        ),
      ),
    );
  }
}

void _toBrief(BuildContext context, Level level, String? topicId) {
  context.go(
    Uri(
      path: AppRoutes.brief,
      queryParameters: <String, String>{
        AppRoutes.modeParam: topicId == null ? 'quick' : 'topic',
        AppRoutes.levelParam: level.id,
        AppRoutes.topicParam: ?topicId,
        AppRoutes.countParam: '$freeQuestionCount',
      },
    ).toString(),
  );
}
