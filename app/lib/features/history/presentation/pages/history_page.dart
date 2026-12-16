import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../../dashboard/presentation/cubit/dashboard_state.dart';
import '../../../progress/domain/entities/progress_overview.dart';
import '../../../progress/presentation/cubit/progress_cubit.dart';
import '../../../progress/presentation/cubit/progress_state.dart';
import '../../../sessions/domain/entities/session_filter.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../../sessions/presentation/widgets/session_filter_tabs.dart';
import '../widgets/history_group.dart';
import '../widgets/history_states.dart';
import '../widgets/history_stats.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<ProgressCubit>()..load(),
      child: BlocSelector<DashboardCubit, DashboardState, bool>(
        selector: (state) =>
            state is DashboardLoaded && state.summary.offersCoding,
        builder: (context, offersCoding) =>
            HistoryView(offersCoding: offersCoding),
      ),
    );
  }
}

class HistoryView extends StatelessWidget {
  const HistoryView({this.offersCoding = false, super.key});

  final bool offersCoding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgressCubit, ProgressState>(
      builder: (context, state) => _Frame(
        child: switch (state) {
          ProgressLoading() => const HistoryBusy(),
          ProgressEmpty() => const HistoryEmpty(),
          ProgressLoaded(:final overview) => _Body(
            overview: overview,
            offersCoding: offersCoding,
          ),
          ProgressError(:final message) => HistoryFailed(message: message),
        },
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: context.pagePadding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: MettleSpace.contentMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.historyTitle, style: context.text.display),
              const SizedBox(height: MettleSpace.s2),
              Text(AppStrings.historySubtitle, style: context.text.bodyLarge),
              SizedBox(height: context.sectionGap),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({required this.overview, required this.offersCoding});

  final ProgressOverview overview;
  final bool offersCoding;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  SessionFilter _filter = SessionFilter.all;

  @override
  Widget build(BuildContext context) {
    final history = widget.overview.history;
    final sessions = _filter.of(history);
    final showCoding = widget.offersCoding || widget.overview.hasCoding;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.sectionGap,
      children: [
        if (showCoding)
          Align(
            alignment: Alignment.centerLeft,
            child: SessionFilterTabs(
              filters: SessionFilter.values,
              selected: _filter,
              onSelected: (filter) => setState(() => _filter = filter),
              countOf: (filter) => filter.of(history).length,
            ),
          ),
        if (sessions.isEmpty)
          _NoneOfType(round: _filter.round ?? SessionRound.interview)
        else ...[
          HistoryStats(
            sessions: sessions,
            filter: showCoding ? _filter : SessionFilter.theory,
          ),
          for (final group in groupByMonth(sessions))
            HistoryGroup(label: group.label, sessions: group.sessions),
        ],
      ],
    );
  }
}

class _NoneOfType extends StatelessWidget {
  const _NoneOfType({required this.round});

  final SessionRound round;

  @override
  Widget build(BuildContext context) {
    final isCoding = round == SessionRound.coding;

    return HistoryEmpty(
      title: isCoding ? AppStrings.historyNoCoding : AppStrings.historyNoTheory,
      body: null,
      action: isCoding
          ? AppStrings.startACodingRound
          : AppStrings.startAnInterview,
      onStart: () => context.go(AppRoutes.dashboard),
    );
  }
}
