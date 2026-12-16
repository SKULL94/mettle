import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/auth_user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/dashboard/domain/entities/user_summary.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/dashboard/presentation/cubit/readiness_cubit.dart';
import '../../features/dashboard/domain/entities/interview_setup.dart';
import '../../features/dashboard/presentation/pages/brief_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/interview/presentation/pages/interview_page.dart';
import '../../features/interview/presentation/pages/scorecard_page.dart';
import '../../features/pro/presentation/pages/pro_page.dart';
import '../../features/progress/presentation/pages/progress_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/sessions/domain/entities/session_round.dart';
import '../di/injection.dart';
import '../widgets/not_found_view.dart';
import '../widgets/shell/shell_destination.dart';
import '../widgets/shell/shell_host.dart';
import 'app_routes.dart';

InterviewSetup _setupFrom(Map<String, String> query) {
  final mode = query[AppRoutes.modeParam] == 'topic'
      ? InterviewMode.topic
      : InterviewMode.quickCheck;
  final count = int.tryParse(query[AppRoutes.countParam] ?? '');

  return InterviewSetup(
    mode: mode,
    level: Level.fromId(query[AppRoutes.levelParam] ?? ''),
    topicId: mode == InterviewMode.topic ? query[AppRoutes.topicParam] : null,
    questionCount: count != null && questionCounts.contains(count)
        ? count
        : freeQuestionCount,
  );
}

const _publicRoutes = <String>{AppRoutes.splash, AppRoutes.signIn};

String? _guard(BuildContext context, GoRouterState state) {
  final signedIn = sl<AuthRepository>().currentUser != null;
  final path = state.uri.path;
  final isPublic = _publicRoutes.contains(path);

  if (!signedIn && !isPublic) return AppRoutes.signIn;
  if (signedIn && path == AppRoutes.signIn) return AppRoutes.dashboard;
  return null;
}

/// The dashboard stays open underneath a session, so its numbers go stale.
bool _refreshDashboard(BuildContext context, GoRouterState state) {
  unawaited(sl<DashboardCubit>().load());
  unawaited(sl<ReadinessCubit>().load());
  return true;
}

GoRouter createRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _AuthListenable(sl<AuthRepository>().changes),
    redirect: _guard,
    routes: [
      GoRoute(path: '/', redirect: (context, state) => AppRoutes.dashboard),
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        name: AppRoutes.signInName,
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRoutes.dashboardName,
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.progress,
        name: AppRoutes.progressName,
        builder: (context, state) =>
            const ShellHost(tab: ShellTab.progress, child: ProgressPage()),
      ),
      GoRoute(
        path: AppRoutes.history,
        name: AppRoutes.historyName,
        builder: (context, state) =>
            const ShellHost(tab: ShellTab.history, child: HistoryPage()),
      ),
      GoRoute(
        path: AppRoutes.brief,
        name: AppRoutes.briefName,
        builder: (context, state) =>
            BriefPage(setup: _setupFrom(state.uri.queryParameters)),
      ),
      GoRoute(
        path: AppRoutes.pro,
        name: AppRoutes.proName,
        builder: (context, state) => const ProPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: AppRoutes.settingsName,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.session,
        name: AppRoutes.sessionName,
        builder: (context, state) => InterviewPage(
          sessionId: state.pathParameters[AppRoutes.idParam]!,
          round:
              state.uri.queryParameters[AppRoutes.roundParam] ==
                  SessionRound.coding.name
              ? SessionRound.coding
              : SessionRound.interview,
        ),
        onExit: _refreshDashboard,
        routes: [
          GoRoute(
            path: 'result',
            name: AppRoutes.scorecardName,
            onExit: _refreshDashboard,
            builder: (context, state) => ScorecardPage(
              sessionId: state.pathParameters[AppRoutes.idParam]!,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const NotFoundView(),
  );
}

final class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Stream<AuthUser?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthUser?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
