import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/core/constants/app_strings.dart';
import 'package:mettle/core/di/injection.dart';
import 'package:mettle/core/storage/app_preferences.dart';
import 'package:mettle/core/theme/app_theme.dart';
import 'package:mettle/core/widgets/mettle/buttons.dart';
import 'package:mettle/features/dashboard/data/models/user_summary_model.dart';
import 'package:mettle/features/dashboard/presentation/cubit/interview_setup_cubit.dart';
import 'package:mettle/features/dashboard/presentation/widgets/first_visit_view.dart';
import 'package:mettle/features/dashboard/presentation/widgets/returning_view.dart';
import 'package:mettle/features/sessions/domain/entities/session_round.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<AppPreferences>(AppPreferences(prefs));
  });
  tearDown(sl.reset);

  late InterviewSetupCubit cubit;

  Future<void> open(
    WidgetTester tester, {
    List<String> levels = const ['easy', 'medium', 'hard'],
    int remaining = 3,
    bool returning = false,
    double width = 1280,
    VoidCallback? onStart,
  }) async {
    tester.view.physicalSize = Size(width, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final summary = UserSummaryModel.fromJson({
      'free_total': 3,
      'free_remaining': remaining,
      'coding_levels': levels,
      'completed_interviews': returning ? 1 : 0,
      'interview_count': returning ? 1 : 0,
    });
    cubit = InterviewSetupCubit();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: BlocBuilder<InterviewSetupCubit, InterviewSetup>(
              builder: (_, setup) => returning
                  ? ReturningView(
                      summary: summary,
                      greetingName: null,
                      setup: setup,
                      starting: false,
                      onStartCoding: onStart ?? () {},
                      onPractise: (_) {},
                      onContinue: null,
                      onOpenInterview: (_) {},
                      onViewAll: () {},
                      onUpgrade: () {},
                      onInvite: () {},
                      onSeeProgress: () {},
                    )
                  : FirstVisitView(
                      summary: summary,
                      setup: setup,
                      starting: false,
                      onStart: onStart ?? () {},
                      onTopic: () {},
                      onContinue: null,
                    ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  PrimaryButton button(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(PrimaryButton, label));

  for (final returning in [false, true]) {
    testWidgets('coding is hidden with no questions (returning: $returning)', (
      tester,
    ) async {
      await sl<AppPreferences>().setRound(SessionRound.coding.name);
      await open(tester, levels: const [], returning: returning);

      expect(find.text(AppStrings.roundCoding), findsNothing);
      expect(find.text(AppStrings.startCodingRound), findsNothing);
    });

    for (final width in const [360.0, 390.0, 700.0, 1440.0]) {
      testWidgets('fits $width wide (returning: $returning)', (tester) async {
        await open(tester, returning: returning, width: width);
        cubit.setRound(SessionRound.coding);
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.startCodingRound), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the choice of round is remembered', (tester) async {
    await open(tester);
    expect(find.text(AppStrings.heroStart), findsOneWidget);

    await tester.tap(find.text(AppStrings.roundCoding));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.startCodingRound), findsOneWidget);
    expect(find.text(AppStrings.heroTopicLink), findsNothing);
    expect(InterviewSetupCubit().state.round, SessionRound.coding);
  });

  testWidgets('a level without questions cannot be started', (tester) async {
    await open(tester, levels: const ['easy']);
    cubit.setRound(SessionRound.coding);
    await tester.pumpAndSettle();

    expect(button(tester, AppStrings.startCodingRound).onPressed, isNull);
    expect(find.text(AppStrings.codingLevelMissing), findsOneWidget);

    await tester.tap(find.text('Junior'));
    await tester.pumpAndSettle();
    expect(button(tester, AppStrings.startCodingRound).onPressed, isNotNull);
  });

  testWidgets('returning users can start one', (tester) async {
    var started = 0;
    await open(tester, returning: true, onStart: () => started++);

    await tester.tap(find.text(AppStrings.startCodingRound));

    expect(started, 1);
  });

  testWidgets('it is not offered with no sessions left', (tester) async {
    await open(tester, returning: true, remaining: 0);

    expect(find.text(AppStrings.startCodingRound), findsNothing);
  });
}
