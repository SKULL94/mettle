class AuthUser {
  const AuthUser({
    required this.id,
    required this.isAnonymous,
    this.email,
    this.displayName,
    this.givenName,
    this.avatarUrl,
    this.isNewAccount = false,
  });

  final String id;
  final bool isAnonymous;
  final String? email;
  final String? displayName;
  final String? givenName;
  final String? avatarUrl;
  final bool isNewAccount;

  String? get greetingName =>
      greetingFirstName(givenName: givenName, fullName: displayName);
}

const _namePrefixes = <String>{
  'md',
  'mohd',
  'mr',
  'mrs',
  'ms',
  'miss',
  'dr',
  'er',
  'prof',
  'sk',
  'sri',
  'shri',
  'smt',
};

String? greetingFirstName({String? givenName, String? fullName}) {
  return _firstRealName(givenName) ?? _firstRealName(fullName);
}

String? _firstRealName(String? value) {
  final tokens = (value ?? '').trim().split(RegExp(r'\s+'));

  for (final token in tokens) {
    if (token.isEmpty) continue;
    final bare = token.toLowerCase().replaceAll(RegExp(r'\.+$'), '');
    if (bare.isEmpty || _namePrefixes.contains(bare)) continue;
    return _capitalised(token);
  }
  return null;
}

String _capitalised(String token) {
  final uniformCase =
      token == token.toLowerCase() || token == token.toUpperCase();
  if (!uniformCase) return token;
  return token[0].toUpperCase() + token.substring(1).toLowerCase();
}
