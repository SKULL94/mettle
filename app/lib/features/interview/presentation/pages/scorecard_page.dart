import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../coding/presentation/widgets/coding_report.dart';
import '../../../share/domain/entities/share_target.dart';
import '../../../share/presentation/widgets/share_sheet.dart';
import '../../domain/entities/interview_topic.dart';
import '../../domain/entities/scorecard.dart';
import '../bloc/scorecard_cubit.dart';
import '../bloc/scorecard_rating_cubit.dart';
import '../bloc/scorecard_state.dart';
import '../widgets/overall_score_card.dart';
import '../widgets/question_audit.dart';
import '../widgets/rubric_bars.dart';
import '../widgets/scorecard_dashboard.dart';
import '../widgets/scorecard_rating.dart';
import '../widgets/session_setup_sheet.dart';
import '../widgets/topic_label.dart';

class ScorecardPage extends StatelessWidget {
  const ScorecardPage({
    required this.sessionId,
    this.embedded = false,
    super.key,
  });

  final String sessionId;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      key: ValueKey(sessionId),
      providers: [
        BlocProvider(
          create: (_) =>
              ScorecardCubit(sessionId: sessionId, getScorecard: sl())..load(),
        ),
        BlocProvider(
          create: (_) =>
              ScorecardRatingCubit(sessionId: sessionId, rateScorecard: sl()),
        ),
      ],
      child: ScorecardView(embedded: embedded),
    );
  }
}

class ScorecardView extends StatelessWidget {
  const ScorecardView({this.embedded = false, super.key});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScorecardCubit, ScorecardState>(
      builder: (context, state) {
        if (!context.isWideWindow) return _CompactScorecard(state: state);

        final body = _WideBody(state: state);
        if (embedded) return body;

        return Scaffold(body: body);
      },
    );
  }
}

class _WideBody extends StatelessWidget {
  const _WideBody({required this.state});

  final ScorecardState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ScorecardLoading() => const _ScorecardSkeleton(),
      ScorecardLoaded(:final scorecard) => ScorecardDashboard(
        scorecard: scorecard,
        onPractice: () => practiceAgain(context, scorecard.topic),
        onShare: () => _share(context, scorecard),
      ),
      ScorecardError(:final message) => _ScorecardError(message: message),
    };
  }
}

Future<void> _share(BuildContext context, Scorecard scorecard) =>
    showShareSheet(context, SessionShareTarget(scorecard.sessionId));

class _CompactScorecard extends StatelessWidget {
  const _CompactScorecard({required this.state});

  final ScorecardState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.scorecard),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: AppStrings.navHome,
          onPressed: () => context.go(AppRoutes.dashboard),
        ),
        actions: [
          if (state case ScorecardLoaded(:final scorecard))
            IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              tooltip: AppStrings.shareAction,
              onPressed: () => _share(context, scorecard),
            ),
        ],
      ),
      body: SafeArea(
        child: switch (state) {
          ScorecardLoading() => const _ScorecardSkeleton(),
          ScorecardLoaded(:final scorecard) => _ScorecardBody(
            scorecard: scorecard,
          ),
          ScorecardError(:final message) => _ScorecardError(message: message),
        },
      ),
      bottomNavigationBar: switch (state) {
        ScorecardLoaded(:final scorecard) => _PracticeBar(scorecard: scorecard),
        _ => null,
      },
    );
  }
}

class _ScorecardBody extends StatelessWidget {
  const _ScorecardBody({required this.scorecard});

  final Scorecard scorecard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppDimens.md),
      children: [
        _SessionMeta(scorecard: scorecard),
        const SizedBox(height: AppDimens.md),
        OverallScoreCard(
          overall: scorecard.overall,
          dimensions: scorecardDimensions(scorecard),
        ),
        const SizedBox(height: AppDimens.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.rubricDimensions,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppDimens.md),
                RubricBars(
                  dimensions: scorecardDimensions(scorecard),
                  showDescriptions: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimens.md),
        const ScorecardRating(),
        const SizedBox(height: AppDimens.xl),
        if (scorecard.followUpCount > 0) ...[
          _FollowUpNote(count: scorecard.followUpCount),
          const SizedBox(height: AppDimens.md),
        ],
        if (scorecard.isCoding)
          CodingReport(turns: scorecard.turns)
        else
          QuestionAudit(turns: scorecard.turns),
      ],
    );
  }
}

class _FollowUpNote extends StatelessWidget {
  const _FollowUpNote({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.subdirectory_arrow_right_rounded,
          size: AppDimens.iconSm,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: AppDimens.sm),
        Expanded(
          child: Text(
            AppStrings.followUpSummary(count),
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _SessionMeta extends StatelessWidget {
  const _SessionMeta({required this.scorecard});

  final Scorecard scorecard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: AppDimens.sm,
      runSpacing: AppDimens.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.sm,
            vertical: AppDimens.xs,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            border: Border.all(
              color: theme.colorScheme.outline,
              width: AppDimens.hairline,
            ),
          ),
          child: Text(
            scorecardTitle(scorecard).toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        Text(
          AppStrings.questionCount(scorecard.questionCount),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _PracticeBar extends StatelessWidget {
  const _PracticeBar({required this.scorecard});

  final Scorecard scorecard;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.md),
        child: FilledButton(
          onPressed: () => practiceAgain(context, scorecard.topic),
          child: Text(practiceLabel(scorecard)),
        ),
      ),
    );
  }
}

Future<void> practiceAgain(BuildContext context, InterviewTopic topic) async {
  final router = GoRouter.of(context);
  if (topic == InterviewTopic.mixed) {
    router.go(AppRoutes.dashboard);
    return;
  }

  final sessionId = await launchSession(context, topic: topic);
  if (sessionId == null) return;

  await router.pushReplacementNamed(
    AppRoutes.sessionName,
    pathParameters: {AppRoutes.idParam: sessionId},
  );
}

class _ScorecardSkeleton extends StatelessWidget {
  const _ScorecardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppDimens.md),
      children: const [
        SkeletonBox.text(width: 160),
        SizedBox(height: AppDimens.md),
        Card(
          child: Padding(
            padding: EdgeInsets.all(AppDimens.lg),
            child: Column(
              children: [
                SkeletonBox.circle(size: AppDimens.scoreRingHero),
                SizedBox(height: AppDimens.lg),
                SkeletonBox.text(width: 220),
              ],
            ),
          ),
        ),
        SizedBox(height: AppDimens.md),
        Card(
          child: Padding(
            padding: EdgeInsets.all(AppDimens.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox.text(width: 140),
                SizedBox(height: AppDimens.md),
                RubricBarsSkeleton(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ScorecardError extends StatelessWidget {
  const _ScorecardError({required this.message});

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
              onPressed: () => context.read<ScorecardCubit>().load(),
              child: const Text(AppStrings.retry),
            ),
            const SizedBox(height: AppDimens.sm),
            TextButton(
              onPressed: () => context.go(AppRoutes.dashboard),
              child: const Text(AppStrings.navHome),
            ),
          ],
        ),
      ),
    );
  }
}
