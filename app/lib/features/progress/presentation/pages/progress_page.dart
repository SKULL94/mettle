import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../../dashboard/presentation/cubit/dashboard_state.dart';
import '../../../interview/presentation/widgets/session_setup_sheet.dart';
import '../../../sessions/presentation/widgets/session_list.dart';
import '../../domain/entities/progress_overview.dart';
import '../cubit/progress_cubit.dart';
import '../cubit/progress_state.dart';
import '../widgets/progress_dashboard.dart';
import '../widgets/round_progress.dart';
import '../widgets/topic_mastery_list.dart';
import '../widgets/trend_card.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<ProgressCubit>()..load(),
      child: BlocSelector<DashboardCubit, DashboardState, bool>(
        selector: (state) =>
            state is DashboardLoaded && state.summary.offersCoding,
        builder: (context, offersCoding) =>
            ProgressView(offersCoding: offersCoding),
      ),
    );
  }
}

class ProgressView extends StatelessWidget {
  const ProgressView({this.offersCoding = false, super.key});

  /// Coding stays hidden until it is offered or the user has done a round.
  final bool offersCoding;

  bool _showsCoding(ProgressOverview overview) =>
      offersCoding || overview.codingTrend.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final isWide = context.isWideWindow;

    return SafeArea(
      child: BlocBuilder<ProgressCubit, ProgressState>(
        builder: (context, state) => switch (state) {
          ProgressLoading() => const _ProgressSkeleton(),
          ProgressEmpty() => const _ProgressEmpty(),
          ProgressLoaded(:final overview) when isWide => ProgressDashboard(
            overview: overview,
            showCoding: _showsCoding(overview),
          ),
          ProgressLoaded(:final overview) => _ProgressBody(
            overview: overview,
            showCoding: _showsCoding(overview),
          ),
          ProgressError(:final message) => _ProgressError(message: message),
        },
      ),
    );
  }
}

class _ProgressBody extends StatelessWidget {
  const _ProgressBody({required this.overview, required this.showCoding});

  final ProgressOverview overview;
  final bool showCoding;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<ProgressCubit>().refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.md,
          AppDimens.md,
          AppDimens.md,
          AppDimens.xl,
        ),
        children: [
          if (showCoding)
            RoundProgress(overview: overview)
          else ...[
            TrendCard(trend: overview.trend),
            const SizedBox(height: AppDimens.xl),
            const SectionHeader(title: AppStrings.topicMastery),
            const SizedBox(height: AppDimens.md),
            TopicMasteryList(mastery: overview.mastery),
          ],
          const SizedBox(height: AppDimens.xl),
          const SectionHeader(title: AppStrings.history),
          const SizedBox(height: AppDimens.md),
          SessionList(
            sessions: overview.history,
            onSelected: (session) => context.pushNamed(
              AppRoutes.scorecardName,
              pathParameters: {AppRoutes.idParam: session.id},
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSkeleton extends StatelessWidget {
  const _ProgressSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppDimens.md),
      children: const [
        TrendCardSkeleton(),
        SizedBox(height: AppDimens.xl),
        TopicMasteryListSkeleton(),
        SizedBox(height: AppDimens.xl),
        SessionListSkeleton(),
      ],
    );
  }
}

class _ProgressEmpty extends StatelessWidget {
  const _ProgressEmpty();

  @override
  Widget build(BuildContext context) {
    final empty = EmptyState(
      icon: Icons.trending_up_rounded,
      title: AppStrings.progressEmptyTitle,
      message: AppStrings.progressEmptyBody,
      actionLabel: AppStrings.startSession,
      onAction: () => _startSession(context),
    );

    if (!context.isWideWindow) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.lg),
          child: empty,
        ),
      );
    }

    return PageFrame(
      children: [
        const PageHeader(
          eyebrow: AppStrings.navAnalytics,
          title: AppStrings.progressTitle,
          subtitle: AppStrings.progressSubtitle,
        ),
        empty,
      ],
    );
  }
}

Future<void> _startSession(BuildContext context) async {
  final router = GoRouter.of(context);
  final cubit = context.read<ProgressCubit>();

  final sessionId = await launchSession(context);
  if (sessionId == null) return;

  await router.pushNamed(
    AppRoutes.sessionName,
    pathParameters: {AppRoutes.idParam: sessionId},
  );
  await cubit.load();
}

class _ProgressError extends StatelessWidget {
  const _ProgressError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.lg),
            FilledButton(
              onPressed: () => context.read<ProgressCubit>().load(),
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
