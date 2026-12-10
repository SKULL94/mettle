import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../coding/presentation/widgets/coding_report.dart';
import '../../domain/entities/scorecard.dart';
import 'overall_score_card.dart';
import 'question_audit.dart';
import 'rubric_bars.dart';
import 'scorecard_rating.dart';
import 'topic_label.dart';

class ScorecardDashboard extends StatelessWidget {
  const ScorecardDashboard({
    required this.scorecard,
    required this.onPractice,
    required this.onShare,
    super.key,
  });

  final Scorecard scorecard;
  final VoidCallback onPractice;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final topic = scorecardTitle(scorecard);

    return PageFrame(
      children: [
        PageHeader(
          eyebrow:
              '${AppStrings.scorecardEyebrow}${AppStrings.metaSeparator}'
              '$topic${AppStrings.metaSeparator}'
              '${AppStrings.questionCount(scorecard.questionCount)}',
          title: AppStrings.scorecard,
          subtitle: AppStrings.scorecardSubtitle,
          actions: [
            OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.dashboard),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppDimens.controlHeight),
              ),
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: AppDimens.iconMd,
              ),
              label: const Text(AppStrings.backToDashboard),
            ),
            OutlinedButton.icon(
              onPressed: onShare,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppDimens.controlHeight),
              ),
              icon: const Icon(Icons.ios_share_rounded, size: AppDimens.iconMd),
              label: const Text(AppStrings.shareAction),
            ),
            FilledButton.icon(
              onPressed: onPractice,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppDimens.controlHeight),
              ),
              icon: const Icon(Icons.replay_rounded, size: AppDimens.iconMd),
              label: Text(practiceLabel(scorecard)),
            ),
          ],
        ),
        PaneRow(
          panes: [
            (
              flex: 4,
              child: OverallScoreCard(
                overall: scorecard.overall,
                dimensions: scorecardDimensions(scorecard),
              ),
            ),
            (
              flex: 8,
              child: WebCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CardHeading(
                      icon: Icons.rule_rounded,
                      title: AppStrings.rubricDimensions,
                    ),
                    const SizedBox(height: AppDimens.lg),
                    RubricBars(
                      dimensions: scorecardDimensions(scorecard),
                      showDescriptions: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.paneGap),
        const ScorecardRating(),
        const SizedBox(height: AppDimens.xl),
        if (scorecard.followUpCount > 0) ...[
          Row(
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
                  AppStrings.followUpSummary(scorecard.followUpCount),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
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
