import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../../share/domain/entities/referral_claim_outcome.dart';
import '../../../share/presentation/cubit/referral_claim_cubit.dart';
import '../../../../core/widgets/mettle_snack_bar.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../cubit/quick_start_cubit.dart';
import '../cubit/quick_start_state.dart';
import '../cubit/readiness_cubit.dart';
import '../widgets/dashboard_busy.dart';
import '../widgets/dashboard_content.dart';
import '../widgets/dashboard_failed.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<DashboardCubit>()..load()),
        BlocProvider.value(value: sl<ReadinessCubit>()..load()),
        BlocProvider(create: (_) => QuickStartCubit(sl())),
        BlocProvider(create: (_) => ReferralClaimCubit(sl())..claim()),
      ],
      child: DashboardView(
        greetingName: sl<AuthRepository>().currentUser?.greetingName,
      ),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({required this.greetingName, super.key});

  final String? greetingName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ReferralClaimCubit, ReferralClaimOutcome?>(
          listenWhen: (_, outcome) => outcome == ReferralClaimOutcome.claimed,
          listener: (context, _) =>
              showMettleSnackBar(context, AppStrings.invitedClaimed),
        ),
        BlocListener<QuickStartCubit, QuickStartState>(listener: _onQuickStart),
      ],
      child: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) => switch (state) {
          DashboardLoading() => const DashboardBusy(),
          DashboardError(:final message) => DashboardFailed(message: message),
          DashboardLoaded(:final summary) => DashboardContent(
            summary: summary,
            greetingName: greetingName,
          ),
        },
      ),
    );
  }

  void _onQuickStart(BuildContext context, QuickStartState state) {
    switch (state) {
      case QuickStartReady(:final sessionId, :final round):
        context.read<QuickStartCubit>().reset();
        context.pushNamed(
          AppRoutes.sessionName,
          pathParameters: {AppRoutes.idParam: sessionId},
          queryParameters: {
            if (round == SessionRound.coding) AppRoutes.roundParam: round.name,
          },
        );
      case QuickStartFailed(:final message):
        showMettleSnackBar(context, message);
      case QuickStartIdle() || QuickStartStarting():
        break;
    }
  }
}
