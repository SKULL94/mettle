import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../dashboard/domain/entities/readiness.dart';
import '../../../dashboard/domain/entities/user_summary.dart';
import '../../../sessions/domain/entities/session_filter.dart';
import '../../../sessions/domain/entities/session_summary.dart';
import '../../../sessions/presentation/widgets/session_filter_tabs.dart';
import '../../../sessions/presentation/widgets/session_list.dart';
import '../../../sessions/presentation/widgets/session_table.dart';
import '../../domain/entities/progress_overview.dart';
import 'coding_skills_card.dart';
import 'readiness_cards.dart';

class ProgressBody extends StatelessWidget {
  const ProgressBody({
    required this.overview,
    this.summary,
    this.readiness,
    super.key,
  });

  final ProgressOverview overview;

  /// Null until the dashboard has loaded it.
  final UserSummary? summary;
  final Readiness? readiness;

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MettleSpace.s6,
      children: [
        if (summary != null)
          ReadinessCards(
            summary: summary,
            readiness: readiness,
            overview: overview,
            showCoding: overview.hasCoding || summary.offersCoding,
          ),
        if (summary?.weakestSkill case final weakest?)
          CodingSkillsCard(
            skills: summary!.codingSkills,
            weakest: weakest,
            rounds: summary.coding.scored,
          ),
        _Sessions(overview: overview),
      ],
    );
  }
}

class _Sessions extends StatefulWidget {
  const _Sessions({required this.overview});

  final ProgressOverview overview;

  @override
  State<_Sessions> createState() => _SessionsState();
}

class _SessionsState extends State<_Sessions> {
  static const _limit = 5;

  SessionFilter _filter = SessionFilter.all;

  void _open(SessionSummary session) => context.pushNamed(
    AppRoutes.scorecardName,
    pathParameters: {AppRoutes.idParam: session.id},
  );

  @override
  Widget build(BuildContext context) {
    final overview = widget.overview;
    final canFilter = overview.hasCoding && overview.hasTheory;
    final filter = canFilter ? _filter : SessionFilter.all;
    final sessions = filter.of(overview.history);
    final latest = sessions.take(_limit).toList();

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
        if (canFilter)
          Align(
            alignment: Alignment.centerLeft,
            child: SessionFilterTabs(
              filters: SessionFilter.values,
              selected: filter,
              onSelected: (filter) => setState(() => _filter = filter),
            ),
          ),
        if (context.isWideWindow)
          SessionTable(sessions: latest, onSelected: _open)
        else
          SessionList(sessions: latest, onSelected: _open),
      ],
    );
  }
}
