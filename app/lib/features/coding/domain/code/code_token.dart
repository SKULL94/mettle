enum CodeTokenKind {
  keyword,
  type,
  method,
  string,
  number,
  annotation,
  comment,
  plain,
}

class CodeToken {
  const CodeToken(this.kind, this.start, this.end);

  final CodeTokenKind kind;
  final int start;
  final int end;
}
