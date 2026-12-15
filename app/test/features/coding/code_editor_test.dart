import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/core/theme/app_theme.dart';
import 'package:mettle/features/coding/presentation/widgets/code_controller.dart';
import 'package:mettle/features/coding/presentation/widgets/code_editor.dart';

void main() {
  Future<CodeController> show(
    WidgetTester tester,
    String code, {
    bool readOnly = false,
    double textScale = 1,
  }) async {
    final controller = CodeController(code: code);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child!,
        ),
        home: Scaffold(
          body: CodeEditor(controller: controller, readOnly: readOnly),
        ),
      ),
    );
    await tester.tapAt(const Offset(200, 50));
    await tester.pump();
    return controller;
  }

  RenderEditable editable(WidgetTester tester) =>
      tester.state<EditableTextState>(find.byType(EditableText)).renderEditable;

  /// The top of a 1-based line in the field and in the line numbers.
  (double, double) tops(WidgetTester tester, String code, int line) {
    final lines = code.split('\n');
    final offset = lines.take(line - 1).fold(0, (sum, l) => sum + l.length + 1);
    final field = editable(tester);
    final caret = field.getLocalRectForCaret(TextPosition(offset: offset));

    final numbers = tester.renderObject<RenderParagraph>(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().startsWith('1\n2'),
      ),
    );
    final digits = [for (var i = 1; i < line; i++) '$i\n'].join().length;
    final box = numbers
        .getBoxesForSelection(
          TextSelection(baseOffset: digits, extentOffset: digits + 1),
        )
        .first;

    return (
      field.localToGlobal(caret.center).dy,
      numbers.localToGlobal(box.toRect().center).dy,
    );
  }

  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets('line numbers line up on $platform at $scale', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = platform;
        final code = List.filled(40, 'final a = 1;').join('\n');
        await show(tester, code, textScale: scale);

        for (final line in [1, 20, 40]) {
          final (field, number) = tops(tester, code, line);
          expect(field, moreOrLessEquals(number, epsilon: 1.5));
        }
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('long lines never wrap', (tester) async {
    final code = '${'final x = 1; ' * 30}\nsecond ☃ 😀 ${'é' * 100}\nthird';
    await show(tester, code);

    final field = editable(tester);
    expect(field.size.height, greaterThan(0));
    final (top, number) = tops(tester, code, 3);
    expect(top, moreOrLessEquals(number, epsilon: 1.5));
  });

  testWidgets('clicking below the code focuses it', (tester) async {
    await show(tester, 'a');
    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.pump();

    await tester.tapAt(const Offset(400, 500));
    await tester.pump();

    expect(editable(tester).hasFocus, isTrue);
  });

  testWidgets('Tab types two spaces and keeps the focus', (tester) async {
    final controller = await show(tester, '');

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);

    expect(controller.text, '  ');
    expect(editable(tester).hasFocus, isTrue);
  });

  testWidgets('Tab does nothing while read-only', (tester) async {
    final controller = await show(tester, 'a', readOnly: true);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);

    expect(controller.text, 'a');
  });

  testWidgets('a new line after a bracket is indented', (tester) async {
    final controller = await show(tester, '  if (a) {');

    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '  if (a) {\n',
        selection: TextSelection.collapsed(offset: 11),
      ),
    );
    await tester.pump();

    expect(controller.text, '  if (a) {\n    ');
    expect(controller.selection.extentOffset, 15);
  });

  testWidgets('pasting is blocked', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, Object?>{'text': 'pasted'}
          : null,
    );
    final controller = await show(tester, 'typed');

    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(modifier);
      await tester.pump();
    }

    expect(controller.text, 'typed');
  });

  testWidgets('typing scrolls the cursor into view', (tester) async {
    final code = List.generate(100, (i) => 'line $i').join('\n');
    final controller = await show(tester, code);

    final typed = '$code!';
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: typed,
        selection: TextSelection.collapsed(offset: typed.length),
      ),
    );
    await tester.pumpAndSettle();

    final field = editable(tester);
    final caret = field.localToGlobal(
      field.getLocalRectForCaret(controller.selection.extent).center,
    );
    expect(caret.dy, inInclusiveRange(0, 600));
  });

  test('reports where the cursor is', () {
    final controller = CodeController(code: 'ab\ncde');
    addTearDown(controller.dispose);

    expect((controller.line, controller.column), (2, 4));
    controller.selection = const TextSelection.collapsed(offset: 0);
    expect((controller.line, controller.column), (1, 1));
  });

  test('inserting replaces what is selected', () {
    final controller = CodeController(code: 'abc')
      ..selection = const TextSelection(baseOffset: 2, extentOffset: 1);
    addTearDown(controller.dispose);

    controller.insert('()');

    expect(controller.text, 'a()c');
    expect(controller.selection.extentOffset, 3);
  });
}
