class PendingReferral {
  const PendingReferral({required this.ref, required this.savedAt});

  static final _pattern = RegExp(r'^[A-Za-z0-9]{10}$');
  static const lifetime = Duration(days: 7);

  final String ref;
  final DateTime savedAt;

  static bool looksValid(String ref) => _pattern.hasMatch(ref);

  bool isExpiredAt(DateTime now) => now.difference(savedAt) > lifetime;
}
