import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/core/constants/app_strings.dart';
import 'package:mettle/core/result/result.dart';
import 'package:mettle/core/theme/app_theme.dart';
import 'package:mettle/features/history/presentation/pages/history_page.dart';
import 'package:mettle/features/interview/domain/entities/interview_topic.dart';
import 'package:mettle/features/progress/domain/entities/progress_overview.dart';
import 'package:mettle/features/progress/domain/repositories/progress_repository.dart';
import 'package:mettle/features/progress/domain/usecases/get_progress_overview.dart';
import 'package:mettle/features/progress/domain/usecases/watch_sessions.dart';
import 'package:mettle/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:mettle/features/progress/presentation/pages/progress_page.dart';
import 'package:mettle/features/sessions/domain/entities/session_round.dart';
import 'package:mettle/features/sessions/domain/entities/session_summary.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements ProgressRepository {}

final _interview = SessionSummary(
  id: 'sesn_1',
  topic: InterviewTopic.fundamentals.id,
  overallScore: 80,
  completedAt: DateTime.utc(2026, 12),
  questionCount: 3,
);

final _coding = SessionSummary(
  id: 'sesn_2',
  topic: '',
  overallScore: 60,
  completedAt: DateTime.utc(2026, 12, 2),
  questionCount: 3,
  round: SessionRound.coding,
);

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget page,
    List<SessionSummary> sessions,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _MockRepository();
    when(repository.watchSessions).thenAnswer((_) => const Stream.empty());
    when(repository.getOverview).thenAnswer(
      (_) async => Success(
        ProgressOverview(trend: const [], mastery: const [], history: sessions),
      ),
    );
    final cubit = ProgressCubit(
      GetProgressOverview(repository),
      WatchSessions(repository),
    );
    addTearDown(cubit.close);
    await cubit.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: BlocProvider<ProgressCubit>.value(value: cubit, child: page),
        ),
      ),
    );
  }

  const pages = {'History': HistoryView(), 'Progress': ProgressView()};
  const sizes = {'phone': Size(390, 2400), 'desktop': Size(1400, 2400)};

  for (final MapEntry(key: name, value: page) in pages.entries) {
    for (final MapEntry(key: device, value: size) in sizes.entries) {
      testWidgets('$name on $device labels each round', (tester) async {
        await show(tester, page, [_coding, _interview], size);

        expect(find.text(AppStrings.codingRound), findsOneWidget);
        expect(find.text(InterviewTopic.fundamentals.label), findsOneWidget);
        expect(find.text(InterviewTopic.fallback.label), findsNothing);
      });

      testWidgets('$name on $device works with only coding rounds', (
        tester,
      ) async {
        await show(tester, page, [_coding], size);

        expect(find.text(AppStrings.codingRound), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
