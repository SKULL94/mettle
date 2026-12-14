import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/core/constants/app_strings.dart';
import 'package:mettle/core/error/failures.dart';
import 'package:mettle/core/result/result.dart';
import 'package:mettle/core/theme/app_theme.dart';
import 'package:mettle/features/coding/domain/entities/coding_review.dart';
import 'package:mettle/features/interview/domain/entities/interview_topic.dart';
import 'package:mettle/features/interview/domain/entities/interview_turn.dart';
import 'package:mettle/features/interview/domain/entities/key_point_result.dart';
import 'package:mettle/features/interview/domain/entities/question.dart';
import 'package:mettle/features/interview/domain/entities/scorecard.dart';
import 'package:mettle/features/interview/domain/entities/turn_score.dart';
import 'package:mettle/features/interview/domain/repositories/interview_repository.dart';
import 'package:mettle/features/interview/domain/usecases/get_scorecard.dart';
import 'package:mettle/features/interview/domain/usecases/rate_scorecard.dart';
import 'package:mettle/features/interview/presentation/bloc/scorecard_cubit.dart';
import 'package:mettle/features/interview/presentation/bloc/scorecard_rating_cubit.dart';
import 'package:mettle/features/interview/presentation/pages/scorecard_page.dart';
import 'package:mettle/features/sessions/domain/entities/session_round.dart';

class _Repository implements InterviewRepository {
  _Repository(this.scorecard);

  final Scorecard? scorecard;

  @override
  Future<Result<Scorecard>> getScorecard(String sessionId) async =>
      switch (scorecard) {
        final found? => Success(found),
        null => const Failed(NotFoundFailure()),
      };

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _scores = CodingScores(
  correctness: 4,
  edgeCases: 3,
  readability: 4,
  flutterIdioms: 3,
);

InterviewTurn _turn({
  String answer = 'void main() {\n  load();\n}',
  bool isBug = false,
  String explanation = '',
}) => InterviewTurn(
  question: const Question(id: 'q1', text: 'Load once', index: 1, total: 3),
  answer: answer,
  review: CodingReview(
    scores: _scores,
    title: 'Load the list once',
    topic: 'State',
    isBug: isBug,
    starterCode: 'theStarterCode();',
    strongAnswer: 'theStrongAnswer();',
    explanation: explanation,
    summary: 'A good start.',
    isCode: true,
    keyPoints: const [
      KeyPointResult(text: 'Loads once', status: KeyPointStatus.covered),
      KeyPointResult(
        text: 'Handles errors',
        status: KeyPointStatus.partial,
        fromFollowUp: true,
      ),
      KeyPointResult(text: 'Disposes', status: KeyPointStatus.missed),
    ],
    comments: const [
      (line: 2, kind: CommentKind.missed, text: 'It loads on every build.'),
      (line: 0, kind: CommentKind.good, text: 'Clear names.'),
    ],
  ),
);

const _followUp = InterviewTurn(
  question: Question(
    id: 'q1-f',
    text: 'What if it fails?',
    index: 1,
    total: 3,
    kind: QuestionKind.followUp,
  ),
  answer: 'I would show a retry button.',
  review: CodingReview(summary: 'That covers errors.'),
);

void main() {
  Future<void> open(
    WidgetTester tester,
    List<InterviewTurn> turns, {
    Size size = const Size(1280, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _Repository(
      Scorecard(
        sessionId: 's1',
        topic: InterviewTopic.mixed,
        turns: turns,
        overall: 70,
        dimensions: const TurnScore(
          correctness: 0,
          depth: 0,
          clarity: 0,
          structure: 0,
        ),
        round: SessionRound.coding,
        codingScores: _scores,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => ScorecardCubit(
                sessionId: 's1',
                getScorecard: GetScorecard(repository),
              )..load(),
            ),
            BlocProvider(
              create: (_) => ScorecardRatingCubit(
                sessionId: 's1',
                rateScorecard: RateScorecard(repository),
              ),
            ),
          ],
          child: const ScorecardView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder code(String text) => find.byWidgetPredicate(
    (widget) => widget is RichText && widget.text.toPlainText().contains(text),
  );

  testWidgets('shows the coding scores instead of the interview ones', (
    tester,
  ) async {
    await open(tester, [_turn(), _followUp]);

    expect(find.text(AppStrings.edgeCases), findsWidgets);
    expect(find.text(AppStrings.clarity), findsNothing);
    expect(find.text('Load the list once'), findsOneWidget);
    expect(find.text('A good start.'), findsOneWidget);
    expect(code('3.5 / 5'), findsOneWidget);
    expect(code('Handles errors (from the follow-up)'), findsOneWidget);
    expect(find.text('What if it fails?'), findsOneWidget);
    expect(find.text('That covers errors.'), findsOneWidget);
  });

  testWidgets('comments sit under the line they are about', (tester) async {
    await open(tester, [_turn()]);

    double top(String text) => tester.getTopLeft(code(text).first).dy;

    expect(top('Clear names.'), lessThan(top('void main() {')));
    expect(top('It loads on every build.'), greaterThan(top('load();')));
  });

  testWidgets('wide screens compare the two answers', (tester) async {
    await open(tester, [_turn()]);

    expect(code('load();'), findsOneWidget);
    expect(code('theStrongAnswer();'), findsOneWidget);
    expect(find.text(AppStrings.originalCode), findsNothing);

    await tester.tap(find.text(AppStrings.strongAnswerTab).first);
    await tester.pumpAndSettle();
    expect(code('load();'), findsNothing);
  });

  testWidgets('phones start on the user\'s own code', (tester) async {
    await open(tester, [_turn()], size: const Size(390, 4000));

    expect(find.text(AppStrings.sideBySide), findsNothing);
    expect(code('load();'), findsOneWidget);
    expect(code('theStrongAnswer();'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a bug shows the original code and the explanation', (
    tester,
  ) async {
    await open(tester, [_turn(isBug: true, explanation: 'It loaded twice.')]);

    expect(find.text('It loaded twice.'), findsOneWidget);
    await tester.tap(find.text(AppStrings.originalCode));
    await tester.pumpAndSettle();
    expect(code('theStarterCode();'), findsOneWidget);
  });

  testWidgets('a bug with no explanation says so', (tester) async {
    await open(tester, [_turn(isBug: true)]);

    expect(find.text(AppStrings.noExplanation), findsOneWidget);
  });

  testWidgets('a skipped question shows only the strong answer', (
    tester,
  ) async {
    await open(tester, [_turn(answer: '')]);

    expect(find.text(AppStrings.skipped), findsOneWidget);
    expect(code('theStrongAnswer();'), findsOneWidget);
    expect(find.text(AppStrings.yourCode), findsNothing);
    expect(find.text(AppStrings.scores), findsNothing);
  });

  for (final width in const [320.0, 390.0, 600.0, 900.0, 1440.0]) {
    testWidgets('fits a window $width wide', (tester) async {
      await open(tester, [
        _turn(isBug: true, explanation: 'It loaded twice.'),
        _followUp,
      ], size: Size(width, 5000));

      expect(tester.takeException(), isNull);
    });
  }
}
