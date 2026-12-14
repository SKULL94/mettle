import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mettle/core/constants/app_strings.dart';
import 'package:mettle/core/error/failures.dart';
import 'package:mettle/core/result/result.dart';
import 'package:mettle/core/router/app_routes.dart';
import 'package:mettle/core/theme/app_theme.dart';
import 'package:mettle/core/widgets/mettle/buttons.dart';
import 'package:mettle/features/coding/data/models/coding_task_model.dart';
import 'package:mettle/features/coding/presentation/widgets/code_editor.dart';
import 'package:mettle/features/interview/domain/entities/question.dart';
import 'package:mettle/features/interview/domain/entities/turn_event.dart';
import 'package:mettle/features/interview/domain/repositories/interview_repository.dart';
import 'package:mettle/features/interview/domain/usecases/skip_question.dart';
import 'package:mettle/features/interview/domain/usecases/submit_answer.dart';
import 'package:mettle/features/interview/domain/usecases/watch_turns.dart';
import 'package:mettle/features/interview/presentation/bloc/interview_bloc.dart';
import 'package:mettle/features/interview/presentation/bloc/interview_event.dart';
import 'package:mettle/features/interview/presentation/pages/interview_page.dart';
import 'package:mettle/features/sessions/domain/entities/session_round.dart';

const _starter = 'void main() {\n  load();\n}';

class _Repository implements InterviewRepository {
  final turns = StreamController<TurnEvent>();
  final submitted = <({String answer, String explanation, bool isCode})>[];
  Result<void> result = const Success(null);
  int skipped = 0;

  @override
  Stream<TurnEvent> watchTurns(String sessionId) => turns.stream;

  @override
  Future<Result<void>> submitAnswer({
    required String sessionId,
    required String turnId,
    required String answer,
    String explanation = '',
    bool isCode = false,
  }) async {
    submitted.add((answer: answer, explanation: explanation, isCode: isCode));
    return result;
  }

  @override
  Future<Result<void>> skipQuestion({
    required String sessionId,
    required String turnId,
  }) async {
    skipped++;
    return result;
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Question _question(
  String id, {
  bool bug = false,
  bool followUp = false,
  List<int>? highlight,
}) => Question(
  id: id,
  text: followUp ? 'Why is line 2 there?' : 'Write a loader',
  index: 1,
  total: 3,
  kind: followUp ? QuestionKind.followUp : QuestionKind.initial,
  reason: followUp ? FollowUpReason.edgeCases : null,
  task: CodingTaskModel.fromJson({
    'type': bug ? 'find_bug' : 'write_code',
    'topic': 'State',
    'title': 'Write a loader',
    'description': 'It should load once.',
    'file_name': 'loader.dart',
    'already_in_project': ['load() fetches the list'],
    'error_message': bug ? 'Bad state: called twice' : '',
    'starter_code': _starter,
    if (followUp) 'submitted_code': '$_starter\n// mine',
    if (followUp) 'highlight': highlight,
  }),
);

void main() {
  late _Repository repository;

  setUp(() => repository = _Repository());

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1280, 900),
    SessionRound round = SessionRound.coding,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/session',
      routes: [
        GoRoute(
          path: '/session',
          builder: (_, _) => BlocProvider(
            create: (_) => InterviewBloc(
              sessionId: 's1',
              watchTurns: WatchTurns(repository),
              submitAnswer: SubmitAnswer(repository),
              skipQuestion: SkipQuestion(repository),
            )..add(const InterviewStarted()),
            child: InterviewView(round: round),
          ),
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => const Text('dashboard'),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
    );
    await tester.pump();
  }

  Future<void> ask(WidgetTester tester, Question question) async {
    repository.turns
      ..add(
        TurnStarted(
          index: 1,
          total: 3,
          kind: question.kind,
          reason: question.reason,
        ),
      )
      ..add(QuestionDone(question));
    await tester.pump();
    await tester.pump();
  }

  Finder editor() => find.descendant(
    of: find.byType(CodeEditor).last,
    matching: find.byType(EditableText),
  );

  Future<void> type(WidgetTester tester, String code) async {
    await tester.enterText(editor(), code);
    await tester.pump();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<PrimaryButton>(find.widgetWithText(PrimaryButton, label))
          .onPressed !=
      null;

  testWidgets('code can be sent once it differs from the starter', (
    tester,
  ) async {
    await open(tester);
    await ask(tester, _question('q1'));

    expect(find.text(AppStrings.writeCode), findsOneWidget);
    expect(find.text('load() fetches the list'), findsOneWidget);
    expect(enabled(tester, AppStrings.submitCode), isFalse);

    await type(tester, '$_starter\n');
    expect(enabled(tester, AppStrings.submitCode), isFalse);

    await type(tester, '  // mine\n$_starter');
    expect(enabled(tester, AppStrings.submitCode), isTrue);

    await tester.tap(find.text(AppStrings.submitCode));
    await tester.pump();

    expect(repository.submitted, [
      (answer: '  // mine\n$_starter', explanation: '', isCode: true),
    ]);
    expect(find.text(AppStrings.grading), findsOneWidget);
    expect(tester.widget<EditableText>(editor()).readOnly, isTrue);
  });

  testWidgets('code survives a failed submit', (tester) async {
    repository.result = const Failed(NetworkFailure('offline'));
    await open(tester);
    await ask(tester, _question('q1'));
    await type(tester, '// mine');

    await tester.tap(find.text(AppStrings.submitCode));
    await tester.pumpAndSettle();

    expect(find.text('offline'), findsOneWidget);
    expect(tester.widget<EditableText>(editor()).controller.text, '// mine');
    expect(enabled(tester, AppStrings.submitCode), isTrue);
  });

  testWidgets('a bug fix is sent with its explanation', (tester) async {
    await open(tester);
    await ask(tester, _question('q3', bug: true));

    expect(find.text('Bad state: called twice'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).first,
      'It loaded on every build.',
    );
    await type(tester, _starter.replaceFirst('load()', 'once()'));
    expect(find.text(AppStrings.linesChanged(1)), findsOneWidget);

    await tester.tap(find.text(AppStrings.submitFix));
    await tester.pump();

    expect(
      repository.submitted.single.explanation,
      'It loaded on every build.',
    );
  });

  testWidgets('changes can be compared and reset', (tester) async {
    await open(tester);
    await ask(tester, _question('q3', bug: true));
    await type(tester, _starter.replaceFirst('load()', 'once()'));

    await tester.tap(find.text(AppStrings.showChanges));
    await tester.pumpAndSettle();
    expect(find.text('−   load();'), findsOneWidget);
    expect(find.text('+   once();'), findsOneWidget);

    await tester.tap(find.text(AppStrings.edit));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.reset));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.reset).last);
    await tester.pumpAndSettle();

    expect(tester.widget<EditableText>(editor()).controller.text, _starter);
    expect(enabled(tester, AppStrings.submitFix), isFalse);
  });

  testWidgets('unmatched brackets show after a pause', (tester) async {
    await open(tester);
    await ask(tester, _question('q1'));
    await type(tester, 'void main() {\n  load(;\n}');

    expect(find.text(AppStrings.unmatchedBracket(2, '(')), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text(AppStrings.unmatchedBracket(2, '(')), findsOneWidget);
    expect(find.text('1 issue'), findsOneWidget);
  });

  testWidgets('a follow-up keeps what was typed in words and in code', (
    tester,
  ) async {
    await open(tester);
    await ask(tester, _question('q1-f', followUp: true, highlight: [2, 2]));

    expect(find.text('Why is line 2 there?'), findsOneWidget);
    expect(find.text('EDGE CASES'), findsOneWidget);
    expect(find.text(AppStrings.resetToStarter), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'Because.');
    await tester.tap(find.text(AppStrings.codeTab));
    await tester.pump();
    expect(enabled(tester, AppStrings.submit), isFalse);
    await type(tester, '// new');
    expect(enabled(tester, AppStrings.submit), isTrue);

    await tester.tap(find.text(AppStrings.textTab));
    await tester.pump();
    await tester.tap(find.text(AppStrings.submit));
    await tester.pump();

    expect(repository.submitted, [
      (answer: 'Because.', explanation: '', isCode: false),
    ]);
  });

  testWidgets('each question starts from its own code', (tester) async {
    await open(tester);
    await ask(tester, _question('q1'));
    await type(tester, '// mine');
    await tester.tap(find.text(AppStrings.skip));
    await tester.pump();
    expect(repository.skipped, 1);

    await ask(tester, _question('q2'));

    expect(tester.widget<EditableText>(editor()).controller.text, _starter);
  });

  testWidgets('phones show one pane at a time and keep the code', (
    tester,
  ) async {
    await open(tester, size: const Size(390, 844));
    await ask(tester, _question('q1'));

    expect(find.text('It should load once.').hitTestable(), findsOneWidget);
    await tester.tap(find.text(AppStrings.codeTab));
    await tester.pump();
    expect(find.text('It should load once.').hitTestable(), findsNothing);

    await tester.tap(find.text(';'));
    await tester.pump();
    await tester.tap(find.text(AppStrings.questionTab));
    await tester.pump();
    await tester.tap(find.text(AppStrings.codeTab));
    await tester.pump();

    expect(tester.widget<EditableText>(editor()).controller.text, '$_starter;');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the symbol keys keep the cursor in the editor', (tester) async {
    await open(tester, size: const Size(390, 844));
    await ask(tester, _question('q1'));
    await tester.tap(find.text(AppStrings.codeTab));
    await tester.pump();
    await tester.tap(editor());
    await tester.pump();

    await tester.tap(find.text('{'));
    await tester.pump();

    expect(tester.widget<EditableText>(editor()).focusNode.hasFocus, isTrue);
  });

  testWidgets('code cannot be pasted', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async =>
          call.method == 'Clipboard.getData' ? {'text': 'pasted'} : null,
    );
    await open(tester);
    await ask(tester, _question('q1'));
    await tester.tap(editor());
    await tester.pump();

    for (final key in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(key);
    }
    await tester.pump();

    expect(tester.widget<EditableText>(editor()).controller.text, _starter);
  });

  for (final round in SessionRound.values) {
    for (final size in const [Size(390, 844), Size(1280, 900)]) {
      testWidgets('ending asks first (${round.name}, ${size.width})', (
        tester,
      ) async {
        await open(tester, size: size, round: round);
        await ask(tester, _question('q1'));
        final end = size.width < 900
            ? find.byTooltip(AppStrings.endSession)
            : find.text(AppStrings.endSession);

        await tester.tap(end);
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.keepGoing));
        await tester.pumpAndSettle();
        expect(find.text('dashboard'), findsNothing);

        await tester.tap(end);
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.endSession).last);
        await tester.pumpAndSettle();
        expect(find.text('dashboard'), findsOneWidget);
      });
    }
  }

  for (final width in const [320.0, 390.0, 600.0, 899.0, 900.0, 1440.0]) {
    testWidgets('fits a window $width wide', (tester) async {
      await open(tester, size: Size(width, 700));
      for (final question in [
        _question('a'),
        _question('b', bug: true),
        _question('c', followUp: true, highlight: [2, 3]),
      ]) {
        await ask(tester, question);
        final tab = find.text(
          question.isFollowUp ? AppStrings.answerTab : AppStrings.codeTab,
        );
        if (width < 900) {
          await tester.tap(tab.first);
          await tester.pump();
        }
        if (question.isFollowUp) {
          await tester.tap(find.text(AppStrings.codeTab));
          await tester.pump();
        } else {
          await type(tester, 'load(');
          await tester.pump(const Duration(seconds: 1));
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}
