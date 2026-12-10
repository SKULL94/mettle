import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/size_class.dart';
import '../../domain/entities/user_summary.dart';
import '../cubit/interview_setup_cubit.dart';
import 'first_visit_hero.dart';
import 'how_it_works_card.dart';
import 'sample_scorecard_card.dart';
import 'side_cards.dart';
import 'start_interview_card.dart';

class FirstVisitView extends StatelessWidget {
  const FirstVisitView({
    required this.summary,
    required this.setup,
    required this.starting,
    required this.onStart,
    required this.onTopic,
    required this.onContinue,
    super.key,
  });

  final UserSummary summary;
  final InterviewSetup setup;
  final bool starting;
  final VoidCallback onStart;
  final VoidCallback onTopic;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final sizeClass = context.sizeClass;
    final gap = sizeClass.isCompact ? MettleSpace.s5 : MettleSpace.s7;
    final stickyCta = sizeClass.hasStickyCta && !setup.isQuickCheck;

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = context.pagePadding;
        final contentWidth = constraints.maxWidth - padding.horizontal;
        final twoColumn = contentWidth >= MettleSpace.twoColumnMinWidth;

        return SingleChildScrollView(
          padding: padding.copyWith(
            bottom: padding.bottom + (stickyCta ? MettleSpace.s6 : 0),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: MettleSpace.contentMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (setup.isQuickCheck)
                    FirstVisitHero(
                      summary: summary,
                      setup: setup,
                      firstInterviewFree: summary.firstInterviewFree,
                      starting: starting,
                      onStart: onStart,
                      onTopic: onTopic,
                    )
                  else
                    StartInterviewCard(
                      summary: summary,
                      setup: setup,
                      onContinue: onContinue,
                    ),
                  SizedBox(height: gap),
                  if (twoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(flex: 3, child: SampleScorecardCard()),
                        SizedBox(width: gap),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const HowItWorksCard(),
                              SizedBox(height: gap),
                              const HowScoredCard(),
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    const SampleScorecardCard(),
                    SizedBox(height: gap),
                    const HowItWorksCard(),
                    if (!sizeClass.isCompact) ...[
                      SizedBox(height: gap),
                      const HowScoredCard(),
                    ],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
