import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../dashboard/domain/entities/user_summary.dart';
import '../../../sessions/domain/entities/session_filter.dart';
import '../../../sessions/domain/entities/session_summary.dart';
import '../../../sessions/presentation/widgets/session_filter_tabs.dart';
import '../../../sessions/presentation/widgets/session_list.dart';
import '../../../sessions/presentation/widgets/session_table.dart';
import '../../domain/entities/progress_overview.dart';
import 'mastery_cards.dart';
import 'readiness_cards.dart';
import 'score_trend_card.dart';

class ProgressBody extends StatefulWidget {
  const ProgressBody({required this.overview, this.summary, super.key});

  final ProgressOverview overview;

  /// Null until the dashboard has loaded it.
  final UserSummary? summary;

  @override
  State<ProgressBody> createState() => _ProgressBodyState();
}

class _ProgressBodyState extends State<ProgressBody> {
  SessionFilter _filter = SessionFilter.all;

  /// Coding stays hidden until it is offered or the user has done a round.
  bool get _showCoding =>
      widget.overview.hasCoding || (widget.summary?.offersCoding ?? false);

  List<SessionFilter> get _filters => [
    SessionFilter.all,
    SessionFilter.theory,
    if (widget.overview.hasCoding) SessionFilter.coding,
  ];

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final sessions = _filter.of(widget.overview.history);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MettleSpace.s6,
      children: [
        if (summary != null)
          ReadinessCards(
            summary: summary,
            overview: widget.overview,
            showCoding: _showCoding,
          ),
        if (_showCoding)
          Wrap(
            spacing: MettleSpace.s4,
            runSpacing: MettleSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SessionFilterTabs(
                filters: _filters,
                selected: _filter,
                onSelected: (filter) => setState(() => _filter = filter),
              ),
              Text(AppStrings.filterNote, style: context.text.bodySmall),
            ],
          ),
        ScoreTrendCard(sessions: sessions),
        PaneRow(
          stacked: !context.isWideWindow,
          panes: [
            (
              flex: 1,
              child: TopicMasteryCard(mastery: widget.overview.mastery),
            ),
            if (summary?.weakestSkill case final weakest?)
              (
                flex: 1,
                child: CodingSkillsCard(
                  skills: summary!.codingSkills,
                  weakest: weakest,
                  rounds: summary.coding.scored,
                ),
              ),
          ],
        ),
        _Sessions(sessions: sessions),
      ],
    );
  }
}

class _Sessions extends StatelessWidget {
  const _Sessions({required this.sessions});

  static const _limit = 5;

  final List<SessionSummary> sessions;

  @override
  Widget build(BuildContext context) {
    final latest = sessions.take(_limit).toList();
    void open(SessionSummary session) => context.pushNamed(
      AppRoutes.scorecardName,
      pathParameters: {AppRoutes.idParam: session.id},
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MettleSpace.s3,
      children: [
        Row(
          children: [
            Expanded(
              child: SectionHeader(
                title: AppStrings.sessions,
                trailing: MetaTag(label: '${sessions.length}'),
              ),
            ),
            TextLink(
              label: AppStrings.seeAllInHistory,
              onTap: () => context.go(AppRoutes.history),
            ),
          ],
        ),
        if (context.isWideWindow)
          SessionTable(sessions: latest, onSelected: open)
        else
          SessionList(sessions: latest, onSelected: open),
      ],
    );
  }
}
