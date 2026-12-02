import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/core/constants/app_strings.dart';
import 'package:mettle/core/theme/app_theme.dart';
import 'package:mettle/features/interview/domain/entities/key_point_result.dart';
import 'package:mettle/features/interview/presentation/widgets/answer_key.dart';

void main() {
  group('KeyPointResult.listFromJson', () {
    test('parses statuses and evidence, unknown status is missed', () {
      final points = KeyPointResult.listFromJson([
        {'text': 'a', 'status': 'covered', 'evidence': 'said a'},
        {'text': 'b', 'status': 'partial'},
        {'text': 'c', 'status': 'something-new'},
        {'status': 'covered'},
      ]);

      expect(points.map((p) => p.status), [
        KeyPointStatus.covered,
        KeyPointStatus.partial,
        KeyPointStatus.missed,
      ]);
      expect(points.first.evidence, 'said a');
    });

    test('null or malformed input is an empty list', () {
      expect(KeyPointResult.listFromJson(null), isEmpty);
      expect(KeyPointResult.listFromJson('oops'), isEmpty);
    });

    test('round-trips through toJson', () {
      const point = KeyPointResult(
        text: 'x',
        status: KeyPointStatus.partial,
        evidence: 'e',
      );
      final back = KeyPointResult.listFromJson([point.toJson()]).single;
      expect(back.status, KeyPointStatus.partial);
      expect(back.evidence, 'e');
    });
  });

  Widget host(Widget child) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  testWidgets('KeyPointsList shows the covered count and each point', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const KeyPointsList(
          points: [
            KeyPointResult(
              text: 'State survives rebuilds',
              status: KeyPointStatus.covered,
              evidence: 'the state stays alive',
            ),
            KeyPointResult(text: 'setState', status: KeyPointStatus.partial),
            KeyPointResult(text: 'immutable', status: KeyPointStatus.missed),
          ],
        ),
      ),
    );

    expect(find.text(AppStrings.keyPointsCovered(1, 3)), findsOneWidget);
    expect(find.text('State survives rebuilds'), findsOneWidget);
    expect(find.text('“the state stays alive”'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byIcon(Icons.timelapse_rounded), findsOneWidget);
    expect(find.byIcon(Icons.cancel_rounded), findsOneWidget);
  });

  testWidgets('StrongAnswerPanel starts collapsed and opens on tap', (
    tester,
  ) async {
    await tester.pumpWidget(host(const StrongAnswerPanel(answer: 'Model')));

    expect(find.text('Model'), findsNothing);
    await tester.tap(find.text(AppStrings.showStrongAnswer));
    await tester.pump();
    expect(find.text('Model'), findsOneWidget);
  });
}
