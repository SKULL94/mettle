import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../dashboard/domain/entities/readiness.dart';
import '../../../dashboard/domain/entities/user_summary.dart';
import '../../../dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../../dashboard/presentation/cubit/dashboard_state.dart';
import '../../../dashboard/presentation/cubit/readiness_cubit.dart';
import '../../../interview/presentation/widgets/session_setup_sheet.dart';
import '../../../sessions/presentation/widgets/session_list.dart';
import '../cubit/progress_cubit.dart';
import '../cubit/progress_state.dart';
import '../widgets/progress_body.dart';
import '../widgets/trend_card_skeleton.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<ProgressCubit>()..load(),
      child: BlocSelector<DashboardCubit, DashboardState, UserSummary?>(
        selector: (state) => state is DashboardLoaded ? state.summary : null,
        builder: (context, summary) => ProgressView(
          summary: summary,
          readiness: context.watch<ReadinessCubit>().state.readiness,
          onRefresh: () => Future.wait([
            context.read<DashboardCubit>().load(),
            context.read<ReadinessCubit>().load(),
          ]),
        ),
      ),
    );
  }
}

class ProgressView extends StatelessWidget {
  const ProgressView({this.summary, this.readiness, this.onRefresh, super.key});

  final UserSummary? summary;
  final Readiness? readiness;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<ProgressCubit, ProgressState>(
        builder: (context, state) => switch (state) {
          ProgressLoading() => const _ProgressSkeleton(),
          ProgressEmpty() => const _ProgressEmpty(),
          ProgressLoaded(:final overview) => _ProgressFrame(
            onRefresh: () => Future.wait([
              context.read<ProgressCubit>().refresh(),
              ?onRefresh?.call(),
            ]),
            child: ProgressBody(
              overview: overview,
              summary: summary,
              readiness: readiness,
            ),
          ),
          ProgressError(:final message) => _ProgressError(message: message),
        },
      ),
    );
  }
}

class _ProgressFrame extends StatelessWidget {
  const _ProgressFrame({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.isWideWindow) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.pagePadding,
          child: child,
        ),
      );
    }

    return PageFrame(
      onRefresh: onRefresh,
      children: [
        PageHeader(
          eyebrow: AppStrings.navAnalytics,
          title: AppStrings.progressTitle,
          subtitle: AppStrings.progressSubtitle,
          actions: [
            OutlinedButton.icon(
              onPressed: onRefresh,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppDimens.controlHeight),
              ),
              icon: const Icon(Icons.refresh_rounded, size: AppDimens.iconMd),
              label: const Text(AppStrings.refresh),
            ),
          ],
        ),
        child,
      ],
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
