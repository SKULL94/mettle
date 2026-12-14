import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/features/coding/domain/code/line_diff.dart';

void main() {
  test('unchanged code has no edits', () {
    final diff = diffLines('a\nb', 'a\nb');

    expect(changedLineCount(diff), 0);
    expect(editedLines(diff), isEmpty);
  });

  test('a replaced line counts once', () {
    final diff = diffLines('a\nb\nc', 'a\nx\nc');

    expect(changedLineCount(diff), 1);
    expect(editedLines(diff), {2});
  });

  test('added lines are marked where they are now', () {
    final diff = diffLines('a\nc', 'a\nb1\nb2\nc');

    expect(changedLineCount(diff), 2);
    expect(editedLines(diff), {2, 3});
  });

  test('a removed line is counted but marks nothing', () {
    final diff = diffLines('a\nb\nc', 'a\nc');

    expect(changedLineCount(diff), 1);
    expect(editedLines(diff), isEmpty);
    expect(diff[1], (kind: DiffKind.removed, text: 'b'));
  });

  test('separate edits are counted separately', () {
    final diff = diffLines('a\nb\nc\nd', 'x\nb\nc\ny');

    expect(changedLineCount(diff), 2);
    expect(editedLines(diff), {1, 4});
  });
}
