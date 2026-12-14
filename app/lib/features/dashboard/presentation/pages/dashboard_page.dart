import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/shell/app_scaffold.dart';
import '../../../../core/widgets/shell/shell_host.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../pro/presentation/pages/pro_page.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../../share/domain/entities/referral_claim_outcome.dart';
import '../../../share/presentation/cubit/referral_claim_cubit.dart';
import '../../../../core/widgets/mettle_snack_bar.dart';
import '../../../../core/widgets/shell/shell_destination.dart';
import '../../domain/entities/user_summary.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../cubit/interview_setup_cubit.dart';
import '../cubit/quick_start_cubit.dart';
import '../cubit/quick_start_state.dart';
import '../widgets/dashboard_skeleton.dart';
import '../widgets/first_visit_view.dart';
import '../widgets/returning_view.dart';
import '../widgets/start_interview_card.dart';
import '../widgets/sticky_cta_bar.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<DashboardCubit>()..load()),
        BlocProvider(create: (_) => InterviewSetupCubit()),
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
          DashboardLoading() => const _Busy(),
          DashboardError(:final message) => _Failed(message: message),
          DashboardLoaded(:final summary) => _Loaded(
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

class _Loaded extends StatelessWidget {
  const _Loaded({required this.summary, required this.greetingName});

  final UserSummary summary;
  final String? greetingName;

  @override
  Widget build(BuildContext context) {
    final starting = context.select<QuickStartCubit, bool>(
      (cubit) => cubit.state is QuickStartStarting,
    );

    return BlocBuilder<InterviewSetupCubit, InterviewSetup>(
      builder: (context, setup) {
        final canContinue = setup.canContinue && !summary.isExhausted;
        final next = summary.next;
        final firstVisit = summary.isFirstVisit;
        final followRecommendation =
            !firstVisit &&
            !summary.isExhausted &&
            setup.topicId == null &&
            next != null;
        final showSticky =
            context.sizeClass.hasStickyCta &&
            !summary.isExhausted &&
            !(firstVisit && setup.isQuickCheck);

        return AppScaffold(
          tab: ShellTab.dashboard,
          state: shellStateFor(summary),
          onSelect: (destination) => context.go(destination.path),
          onAccount: (action) => onAccountAction(context, action),
          onSeePlans: () => openPro(context),
          onUpgrade: () => openPro(context),
          bottomBar: showSticky
              ? StickyCtaBar(
                  summaryLine: followRecommendation
                      ? '${next.topicName} · '
                            '${AppStrings.briefQuestions(next.questionCount)} '
                            '· ${AppStrings.briefAbout(next.minutes)}'
                      : summaryLine(context, summary, setup),
                  freeRemaining: summary.freeRemaining,
                  label: switch (true) {
                    _ when followRecommendation => AppStrings.recPractise(
                      next.topicName,
                    ),
                    _ when firstVisit && canContinue =>
                      AppStrings.startContinue,
                    _ when firstVisit => AppStrings.startContinueDisabled,
                    _ => null,
                  },
                  onContinue: followRecommendation
                      ? () => _practise(context, next)
                      : canContinue
                      ? () => _toBrief(context, setup)
                      : null,
                )
              : null,
          body: firstVisit
              ? FirstVisitView(
                  summary: summary,
                  setup: setup,
                  starting: starting,
                  onStart: () => context.read<QuickStartCubit>().start(
                    setup.level,
                    round: summary.offersCoding
                        ? setup.round
                        : SessionRound.interview,
                  ),
                  onTopic: () => context.read<InterviewSetupCubit>().setMode(
                    InterviewMode.topic,
                  ),
                  onContinue: canContinue
                      ? () => _toBrief(context, setup)
                      : null,
                )
              : ReturningView(
                  summary: summary,
                  greetingName: greetingName,
                  setup: setup,
                  starting: starting,
                  onStartCoding: () => context.read<QuickStartCubit>().start(
                    setup.level,
                    round: SessionRound.coding,
                  ),
                  onPractise: (item) => _practise(context, item),
                  onContinue: canContinue
                      ? () => _toBrief(context, setup)
                      : null,
                  onOpenInterview: (item) => context.pushNamed(
                    AppRoutes.scorecardName,
                    pathParameters: {AppRoutes.idParam: item.sessionId},
                  ),
                  onViewAll: () => context.go(AppRoutes.history),
                  onUpgrade: () => openPro(context),
                  onInvite: () => openPro(context),
                  onSeeProgress: () => context.go(AppRoutes.progress),
                ),
        );
      },
    );
  }
}

void _practise(BuildContext context, Recommendation next) {
  _toBrief(
    context,
    InterviewSetup(
      mode: InterviewMode.topic,
      level: next.level,
      topicId: next.topicId,
      questionCount: next.questionCount,
    ),
  );
}

void _toBrief(BuildContext context, InterviewSetup setup) {
  context.go(
    Uri(
      path: AppRoutes.brief,
      queryParameters: <String, String>{
        AppRoutes.modeParam: setup.isQuickCheck ? 'quick' : 'topic',
        AppRoutes.levelParam: setup.level.id,
        if (setup.topicId != null) AppRoutes.topicParam: setup.topicId!,
        AppRoutes.countParam: '${setup.questionCount}',
      },
    ).toString(),
  );
}

class _Busy extends StatelessWidget {
  const _Busy();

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

class _Failed extends StatelessWidget {
  const _Failed({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.bgPage,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: AppStrings.retry,
                onPressed: () => context.read<DashboardCubit>().load(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
