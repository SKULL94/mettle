import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../sessions/domain/entities/session_filter.dart';
import '../../../sessions/domain/entities/session_summary.dart';

typedef _Tile = ({String label, String value, String? note, Color? color});

class HistoryStats extends StatelessWidget {
  const HistoryStats({required this.sessions, required this.filter, super.key});

  /// Already filtered.
  final List<SessionSummary> sessions;
  final SessionFilter filter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final totals = _Totals(sessions);
    final theory = _Totals(SessionFilter.theory.of(sessions));
    final coding = _Totals(SessionFilter.coding.of(sessions));
    final followUps = totals.sum((session) => session.followUpCount);

    return _TileGrid(
      tiles: [
        (
          label: AppStrings.historyCompleted,
          value: '${sessions.length}',
          note: filter == SessionFilter.all
              ? AppStrings.historySplit(
                  theory.sessions.length,
                  coding.sessions.length,
                )
              : null,
          color: null,
        ),
        if (filter == SessionFilter.all) ...[
          (
            label: AppStrings.historyTheoryAverage,
            value: theory.average,
            note: theory.note,
            color: colors.accentText,
          ),
          (
            label: AppStrings.historyCodingAverage,
            value: coding.average,
            note: coding.note,
            color: colors.coding,
          ),
        ] else ...[
          (
            label: AppStrings.historyAverage,
            value: totals.average,
            note: totals.skippedNote,
            color: null,
          ),
          (
            label: AppStrings.historyBest,
            value: totals.best,
            note: null,
            color: null,
          ),
        ],
        (
          label: AppStrings.historyAnswered,
          value: '${totals.sum((session) => session.answeredCount)}',
          note: followUps > 0 ? AppStrings.historyFollowUps(followUps) : null,
          color: null,
        ),
        (
          label: AppStrings.historySkipped,
          value: '${totals.sum((session) => session.skippedCount)}',
          note: totals.singleSkip,
          color: null,
        ),
      ],
    );
  }
}

class _Totals {
  const _Totals(this.sessions);

  final List<SessionSummary> sessions;

  List<int> get _scores => [
    for (final session in sessions)
      if (!session.allSkipped) session.overallScore,
  ];

  String get average => _scores.isEmpty
      ? AppStrings.noScore
      : '${(_scores.reduce((a, b) => a + b) / _scores.length).round()}';

  String get best =>
      _scores.isEmpty ? AppStrings.noScore : '${_scores.reduce(max)}';

  String? get skippedNote {
    final skipped = sessions.where((session) => session.allSkipped).length;
    return skipped == 0 ? null : AppStrings.historyAllSkipped(skipped);
  }

  String? get note {
    final parts = [
      if (_scores.isNotEmpty) AppStrings.historyBestOf(_scores.reduce(max)),
      ?skippedNote,
    ];
    return parts.isEmpty ? null : parts.join(AppStrings.metaSeparator);
  }

  /// Set when every skipped question comes from one fully skipped session.
  String? get singleSkip {
    final skipped = sessions.where((session) => session.skippedCount > 0);
    if (skipped.length != 1 || !skipped.first.allSkipped) return null;
    return AppStrings.historySkippedInOne(
      skipped.first.skippedCount,
      coding: skipped.first.isCoding,
    );
  }

  int sum(int Function(SessionSummary session) count) =>
      sessions.fold(0, (total, session) => total + count(session));
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    final columns = switch (context.sizeClass) {
      SizeClass.compact => 2,
      SizeClass.medium => 3,
      SizeClass.expanded => 5,
    };

    return SurfaceCard(
      child: Column(
        spacing: MettleSpace.s3,
        children: [
          for (var start = 0; start < tiles.length; start += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MettleSpace.s3,
                children: [
                  for (var index = start; index < start + columns; index++)
                    Expanded(
                      child: index < tiles.length
                          ? _StatTile(tile: tiles[index])
                          : const SizedBox(),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.tile});

  final _Tile tile;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final note = tile.note;

    return Container(
      padding: const EdgeInsets.all(MettleSpace.s4),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(MettleSpace.rMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: MettleSpace.s1,
        children: [
          Text(
            tile.label,
            style: styles.caption.copyWith(color: colors.textSecondary),
          ),
          Text(
            tile.value,
            style: styles.monoLarge.copyWith(
              color: tile.color ?? colors.textPrimary,
            ),
          ),
          if (note != null) Text(note, style: styles.caption),
        ],
      ),
    );
  }
}
