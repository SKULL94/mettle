import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../sessions/domain/entities/session_summary.dart';
import 'history_row.dart';

class HistoryGroup extends StatelessWidget {
  const HistoryGroup({required this.label, required this.sessions, super.key});

  final String label;
  final List<SessionSummary> sessions;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: CardTitle(text: label)),
              const SizedBox(width: MettleSpace.s3),
              MetaPill(label: AppStrings.historyCount(sessions.length)),
            ],
          ),
          const SizedBox(height: MettleSpace.s3),
          for (final (index, session) in sessions.indexed) ...[
            if (index > 0) const SizedBox(height: MettleSpace.s3),
            HistoryRow(
              session: session,
              onTap: () => context.pushNamed(
                AppRoutes.scorecardName,
                pathParameters: {AppRoutes.idParam: session.id},
              ),
            ),
          ],
        ],
      ),
    );
  }
}

List<({String label, List<SessionSummary> sessions})> groupByMonth(
  List<SessionSummary> sessions,
) {
  final sorted = [...sessions]
    ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

  final groups = <({String label, List<SessionSummary> sessions})>[];

  for (final session in sorted) {
    final label = _monthLabel(session.completedAt.toLocal());
    if (groups.isNotEmpty && groups.last.label == label) {
      groups.last.sessions.add(session);
      continue;
    }
    groups.add((label: label, sessions: [session]));
  }

  return groups;
}

String _monthLabel(DateTime when) {
  final now = DateTime.now();
  final month = AppStrings.months[when.month - 1];

  if (when.year == now.year && when.month == now.month) {
    return AppStrings.historyThisMonth;
  }
  if (when.year == now.year) return month;

  return '$month ${when.year}';
}
