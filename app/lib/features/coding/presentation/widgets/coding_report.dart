import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../interview/domain/entities/interview_turn.dart';
import '../../../interview/domain/entities/key_point_result.dart';
import '../../../interview/presentation/widgets/rubric_bars.dart';
import '../../domain/entities/coding_review.dart';
import 'code_review_card.dart';
import 'coding_key_points.dart';
import 'reviewed_code.dart';

/// The question-by-question part of a coding round's scorecard.
class CodingReport extends StatelessWidget {
  const CodingReport({required this.turns, super.key});

  final List<InterviewTurn> turns;

  @override
  Widget build(BuildContext context) {
    final questions = turns.where((turn) => !turn.question.isFollowUp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final turn in questions)
          if (turn.review case final review?)
            Padding(
              padding: const EdgeInsets.only(bottom: MettleSpace.s12),
              child: _QuestionReport(
                turn: turn,
                review: review,
                followUps: [
                  for (final other in turns)
                    if (other.question.isFollowUp &&
                        other.question.index == turn.question.index)
                      other,
                ],
              ),
            ),
      ],
    );
  }
}

class _QuestionReport extends StatelessWidget {
  const _QuestionReport({
    required this.turn,
    required this.review,
    required this.followUps,
  });

  final InterviewTurn turn;
  final CodingReview review;
  final List<InterviewTurn> followUps;

  @override
  Widget build(BuildContext context) {
    final code = turn.answer ?? '';
    const gap = SizedBox(height: MettleSpace.s4, width: MettleSpace.s4);
    final skipped = code.trim().isEmpty;

    final scores = review.scores;
    final bars = scores == null || skipped
        ? null
        : _Card(
            title: AppStrings.scores,
            child: RubricBars(dimensions: codingDimensions(scores)),
          );
    final points = review.keyPoints.isEmpty ? null : _points(review.keyPoints);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(turn: turn, review: review, skipped: skipped),
        gap,
        if (context.isWideWindow && bars != null && points != null)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 4, child: bars),
                gap,
                Expanded(flex: 5, child: points),
              ],
            ),
          )
        else ...[
          ?bars,
          if (bars != null && points != null) gap,
          ?points,
        ],
        gap,
        CodeReviewCard(code: code, review: review),
        for (final followUp in followUps) ...[gap, _FollowUp(followUp)],
      ],
    );
  }

  Widget _points(List<KeyPointResult> points) => _Card(
    title: AppStrings.strongAnswerCovers,
    child: CodingKeyPoints(points: points),
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.turn,
    required this.review,
    required this.skipped,
  });

  final InterviewTurn turn;
  final CodingReview review;
  final bool skipped;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final title = review.title.isEmpty ? turn.question.text : review.title;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.reportKicker(turn.question.index, review.topic),
                style: styles.overline,
              ),
              const SizedBox(height: MettleSpace.s2),
              Text(title, style: styles.titleLarge),
              const SizedBox(height: MettleSpace.s2),
              Text(
                skipped ? AppStrings.skipped : review.summary,
                style: styles.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: MettleSpace.s4),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(
            horizontal: MettleSpace.s4,
            vertical: MettleSpace.s3,
          ),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: (review.scores?.average ?? 0).toStringAsFixed(1),
                  style: styles.headline,
                ),
                TextSpan(
                  text: ' ${AppStrings.outOfFive}',
                  style: styles.caption,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FollowUp extends StatelessWidget {
  const _FollowUp(this.turn);

  final InterviewTurn turn;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final answer = turn.answer ?? '';
    final review = turn.review;

    return _Card(
      title: AppStrings.followUpTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(turn.question.text, style: styles.labelLarge),
          const SizedBox(height: MettleSpace.s3),
          if (answer.trim().isEmpty)
            Text(AppStrings.skipped, style: styles.bodyMedium)
          else if (review?.isCode ?? false)
            ReviewedCode(code: answer)
          else
            Text(answer, style: styles.bodyMedium),
          if (review != null &&
              review.summary.isNotEmpty &&
              answer.trim().isNotEmpty) ...[
            const SizedBox(height: MettleSpace.s3),
            Text(review.summary, style: styles.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(text: title),
          const SizedBox(height: MettleSpace.s4),
          child,
        ],
      ),
    );
  }
}
