import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/size_class.dart';
import '../../domain/entities/readiness.dart';
import '../../domain/entities/user_summary.dart';
import '../cubit/readiness_state.dart';
import 'card_row.dart';
import 'coding_card.dart';
import 'dashboard_page_frame.dart';
import 'limit_cards.dart';
import 'readiness_panel.dart';
import 'recent_sessions_card.dart';
import 'scoring_card.dart';
import 'session_heading.dart';
import 'theory_card.dart';

class DashboardBody extends StatefulWidget {
  const DashboardBody({
    required this.summary,
    required this.state,
    required this.greetingName,
    required this.starting,
    required this.onLevel,
    required this.onRetry,
    required this.onStartTheory,
    required this.onStartCoding,
    required this.onOpenSession,
    required this.onHistory,
    required this.onProgress,
    required this.onPlans,
    super.key,
  });

  final UserSummary summary;
  final ReadinessState state;
  final String greetingName;
  final bool starting;
  final ValueChanged<Level> onLevel;
  final VoidCallback onRetry;

  /// Starts a topic, or a mix of them for null.
  final ValueChanged<String?> onStartTheory;
  final VoidCallback onStartCoding;
  final ValueChanged<String> onOpenSession;
  final VoidCallback onHistory;
  final VoidCallback onProgress;
  final VoidCallback onPlans;

  @override
  State<DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<DashboardBody> {
  final _scoringKey = GlobalKey();

  void _showScoring() {
    final target = _scoringKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: context.motion(const Duration(milliseconds: 300)),
      curve: Curves.easeOut,
    );
  }

  void _next() {
    final step = widget.state.readiness?.nextStep;
    if (step == null) return;
    if (step.kind == NextStepKind.coding) return widget.onStartCoding();
    widget.onStartTheory(step.topicId);
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final readiness = widget.state.readiness;
    final exhausted = summary.isExhausted;

    return DashboardPageFrame(
      builder: (context, cardWidth) => [
        _Reloading(
          active: _switchingLevel,
          child: ReadinessPanel(
            state: widget.state,
            freeFirst: summary.firstInterviewFree,
            starting: widget.starting,
            onNext: exhausted ? null : _next,
            onHowScored: _showScoring,
            onFeedback: widget.onOpenSession,
            onRetry: widget.onRetry,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MettleSpace.s5,
          children: [
            SessionHeading(
              summary: summary,
              greetingName: widget.greetingName,
              level: widget.state.level,
              onLevel: widget.onLevel,
            ),
            _Reloading(
              active: _switchingLevel,
              child: exhausted ? _limitCards() : _roundCards(cardWidth),
            ),
          ],
        ),
        if (readiness != null)
          CardRow(
            start: RecentSessionsCard(
              sessions: readiness.recent,
              unfinished: summary.unfinishedSessions,
              rules: readiness.rules,
              width: cardWidth,
              onOpen: widget.onOpenSession,
              onViewAll: widget.onHistory,
            ),
            end: ScoringCard(key: _scoringKey, rules: readiness.rules),
          ),
      ],
    );
  }

  bool get _switchingLevel =>
      widget.state is ReadinessLoading && widget.state.readiness != null;

  Widget _roundCards(double cardWidth) {
    final readiness = widget.state.readiness;
    final level = widget.state.level;

    return CardRow(
      start: TheoryCard(
        readiness: readiness,
        topics: readiness?.topics ?? _topicsFor(level),
        width: cardWidth,
        onStart: widget.onStartTheory,
      ),
      end: CodingCard(
        readiness: readiness,
        offered:
            readiness?.codingOffered ??
            widget.summary.codingLevels.contains(level),
        starting: widget.starting,
        onStart: widget.onStartCoding,
      ),
    );
  }

  Widget _limitCards() => CardRow(
    start: ProgressSummaryCard(
      summary: widget.summary,
      onSeeProgress: widget.onProgress,
    ),
    end: ProOfferCard(
      summary: widget.summary,
      onUpgrade: widget.onPlans,
      onInvite: widget.onPlans,
    ),
  );

  List<ReadinessTopic> _topicsFor(Level level) => [
    for (final topic in widget.summary.topicsFor(level))
      ReadinessTopic(id: topic.id, name: topic.name),
  ];
}

/// Keeps the last level on screen, but not tappable, until the new one loads.
class _Reloading extends StatelessWidget {
  const _Reloading({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => AbsorbPointer(
    absorbing: active,
    child: ExcludeFocus(
      excluding: active,
      child: AnimatedOpacity(
        opacity: active ? 0.5 : 1,
        duration: context.motion(MettleMotion.base),
        child: child,
      ),
    ),
  );
}
