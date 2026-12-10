import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/interview_row.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/entities/session_summary.dart';
import 'round_chip.dart';
import 'session_title.dart';

class SessionRow extends StatelessWidget {
  const SessionRow({required this.session, required this.onTap, super.key});

  final SessionSummary session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimens.rowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.md,
            vertical: AppDimens.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      sessionTitle(session),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppDimens.xs),
                    Text(_subtitle(session), style: theme.textTheme.bodySmall),
                    const SizedBox(height: AppDimens.sm),
                    RoundChip(round: session.round, muted: session.allSkipped),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.sm),
              if (session.allSkipped)
                Text(AppStrings.allSkipped, style: theme.textTheme.bodySmall)
              else
                Text(
                  '${session.overallScore}',
                  style: context.text.monoLarge.copyWith(
                    color: bandColor(context, bandOf(session.overallScore)),
                  ),
                ),
              Icon(
                Icons.chevron_right_rounded,
                size: AppDimens.iconMd,
                color: theme.textTheme.labelSmall?.color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _subtitle(SessionSummary session) =>
      '${interviewDateLabel(session.completedAt.toLocal())}${AppStrings.metaSeparator}'
      '${AppStrings.questionCount(session.questionCount)}';
}

class SessionRowSkeleton extends StatelessWidget {
  const SessionRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: AppDimens.rowHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SkeletonBox.text(width: 140),
                  SizedBox(height: AppDimens.sm),
                  SkeletonBox.text(width: 90),
                ],
              ),
            ),
            SizedBox(width: AppDimens.sm),
            SkeletonBox(width: 88, radius: AppDimens.radiusPill),
          ],
        ),
      ),
    );
  }
}
