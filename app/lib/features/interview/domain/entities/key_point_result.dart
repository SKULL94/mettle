enum KeyPointStatus {
  covered,
  partial,
  missed;

  static KeyPointStatus parse(Object? value) => switch (value) {
    'covered' => KeyPointStatus.covered,
    'partial' => KeyPointStatus.partial,
    _ => KeyPointStatus.missed,
  };
}

class KeyPointResult {
  const KeyPointResult({
    required this.text,
    required this.status,
    this.evidence = '',
  });

  final String text;
  final KeyPointStatus status;
  final String evidence;

  static List<KeyPointResult> listFromJson(Object? value) {
    if (value is! List) return const <KeyPointResult>[];
    return [
      for (final item in value.whereType<Map<String, dynamic>>())
        if (item['text'] is String && (item['text'] as String).isNotEmpty)
          KeyPointResult(
            text: item['text'] as String,
            status: KeyPointStatus.parse(item['status']),
            evidence: item['evidence'] as String? ?? '',
          ),
    ];
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'text': text,
    'status': status.name,
    'evidence': evidence,
  };
}
