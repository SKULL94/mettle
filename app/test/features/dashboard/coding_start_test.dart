import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/core/constants/dashboard_strings.dart';
import 'package:mettle/core/theme/app_theme.dart';
import 'package:mettle/core/widgets/mettle/buttons.dart';
import 'package:mettle/features/dashboard/data/models/readiness_model.dart';
import 'package:mettle/features/dashboard/data/models/user_summary_model.dart';
import 'package:mettle/features/dashboard/domain/entities/user_summary.dart';
import 'package:mettle/features/dashboard/presentation/cubit/readiness_state.dart';
import 'package:mettle/features/dashboard/presentation/widgets/dashboard_body.dart';

Map<String, dynamic> _readiness({
  required bool theoryDone,
  required bool offered,
}) => {
  'level': 'junior',
  'state': theoryDone ? 'partial' : 'not_started',
  'overall': {'score': null, 'band': null},
  'theory': {
    'score': theoryDone ? 60 : null,
    'band': theoryDone ? 'developing' : null,
    'count': theoryDone ? 1 : 0,
    'last_score': theoryDone ? 60 : null,
    'last_at': theoryDone ? '2026-12-01T10:00:00Z' : null,
  },
  'coding': {
    'score': null,
    'band': null,
    'count': 0,
    'last_score': null,
    'last_at': null,
  },
  'total_sessions': theoryDone ? 1 : 0,
  'sessions_to_final': theoryDone ? 2 : 3,
  'weights': {'theory': 0.5, 'coding': 0.5},
  'window': 3,
  'final_min_sessions': 3,
  'bands': {'developing': 40, 'interview_ready': 70},
  'next_step': {
    'kind': theoryDone && offered ? 'coding' : 'theory',
    'topic_id': theoryDone && offered ? null : 'navigation-basics',
    'topic_name': theoryDone && offered ? null : 'Navigation',
  },
  'weakest_topic': null,
  'topics': [
    {
      'id': 'fundamentals',
      'name': 'Flutter & Dart Fundamentals',
      'last_score': theoryDone ? 60 : null,
    },
    {'id': 'navigation-basics', 'name': 'Navigation', 'last_score': null},
  ],
  'recent_sessions': <Map<String, dynamic>>[],
  'coding_offered': offered,
};

void main() {
  Future<void> open(
    WidgetTester tester, {
    bool offered = true,
    int remaining = 3,
    bool returning = false,
    double width = 1280,
    VoidCallback? onStart,
    ReadinessState? state,
  }) async {
    tester.view.physicalSize = Size(width, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: DashboardBody(
            summary: UserSummaryModel.fromJson({
              'free_total': 3,
              'free_remaining': remaining,
              'coding_levels': [if (offered) 'easy'],
            }),
            state:
                state ??
                ReadinessLoaded(
                  Level.junior,
                  ReadinessModel.fromJson(
                    _readiness(theoryDone: returning, offered: offered),
                  ),
                ),
            greetingName: '',
            starting: false,
            onLevel: (_) {},
            onRetry: () {},
            onStartTheory: (_) {},
            onStartCoding: onStart ?? () {},
            onOpenSession: (_) {},
            onHistory: () {},
            onProgress: () {},
            onPlans: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final returning in [false, true]) {
    testWidgets('a level without questions says so (returning: $returning)', (
      tester,
    ) async {
      await open(tester, offered: false, returning: returning);

      expect(find.text(DashboardStrings.startCoding), findsNothing);
      expect(find.text(DashboardStrings.codingSoon), findsOneWidget);
    });

    for (final width in const [360.0, 390.0, 700.0, 768.0, 1440.0]) {
      testWidgets('fits $width wide (returning: $returning)', (tester) async {
        await open(tester, returning: returning, width: width);

        expect(find.text(DashboardStrings.startCoding), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the filled button is the next step', (tester) async {
    await open(tester);
    expect(
      find.widgetWithText(SecondaryButton, DashboardStrings.startCoding),
      findsOneWidget,
    );

    await open(tester, returning: true);
    expect(
      find.widgetWithText(PrimaryButton, DashboardStrings.startCoding),
      findsNWidgets(2),
    );
    expect(
      find.widgetWithText(SecondaryButton, DashboardStrings.startInterview),
      findsOneWidget,
    );
  });

  testWidgets('a coding round can be started', (tester) async {
    var started = 0;
    await open(tester, onStart: () => started++);

    await tester.tap(find.text(DashboardStrings.startCoding));

    expect(started, 1);
  });

  testWidgets('rounds can still be started without a score', (tester) async {
    var started = 0;
    await open(
      tester,
      state: const ReadinessFailed(Level.junior),
      onStart: () => started++,
    );

    expect(find.text(DashboardStrings.loadFailed), findsOneWidget);
    await tester.tap(find.text(DashboardStrings.startCoding));

    expect(started, 1);
  });

  testWidgets('it is not offered with no sessions left', (tester) async {
    await open(tester, returning: true, remaining: 0);

    expect(find.text(DashboardStrings.startCoding), findsNothing);
  });
}
