import 'dart:math' as math;

enum DiffKind { same, removed, added }

typedef DiffLine = ({DiffKind kind, String text});

/// Compares two pieces of code line by line.
List<DiffLine> diffLines(String before, String after) {
  final a = before.split('\n');
  final b = after.split('\n');

  // common[i][j] is how many lines a[i..] and b[j..] share, in order.
  final common = List.generate(
    a.length + 1,
    (_) => List.filled(b.length + 1, 0),
  );
  for (var i = a.length - 1; i >= 0; i--) {
    for (var j = b.length - 1; j >= 0; j--) {
      common[i][j] = a[i] == b[j]
          ? common[i + 1][j + 1] + 1
          : math.max(common[i + 1][j], common[i][j + 1]);
    }
  }

  final lines = <DiffLine>[];
  var i = 0;
  var j = 0;
  while (i < a.length || j < b.length) {
    if (i < a.length && j < b.length && a[i] == b[j]) {
      lines.add((kind: DiffKind.same, text: a[i]));
      i++;
      j++;
    } else if (j == b.length ||
        (i < a.length && common[i + 1][j] >= common[i][j + 1])) {
      lines.add((kind: DiffKind.removed, text: a[i++]));
    } else {
      lines.add((kind: DiffKind.added, text: b[j++]));
    }
  }
  return lines;
}

/// Line numbers in the new code that are not in the old one.
Set<int> editedLines(List<DiffLine> diff) {
  final edited = <int>{};
  var line = 0;
  for (final entry in diff) {
    if (entry.kind == DiffKind.removed) continue;
    line++;
    if (entry.kind == DiffKind.added) edited.add(line);
  }
  return edited;
}

/// Replacing one line with another counts as one change, not two.
int changedLineCount(List<DiffLine> diff) {
  var total = 0;
  var removed = 0;
  var added = 0;
  for (final entry in diff) {
    switch (entry.kind) {
      case DiffKind.removed:
        removed++;
      case DiffKind.added:
        added++;
      case DiffKind.same:
        total += math.max(removed, added);
        removed = 0;
        added = 0;
    }
  }
  return total + math.max(removed, added);
}
