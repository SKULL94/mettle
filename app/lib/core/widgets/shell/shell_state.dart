import 'package:flutter/foundation.dart';

@immutable
final class ShellState {
  const ShellState({
    required this.name,
    required this.email,
    required this.freeRemaining,
    required this.freeTotal,
    required this.completedInterviews,
    this.bonusCredits = 0,
    this.verdictUnlocked = false,
    this.sessionsToVerdict,
  });

  final String name;
  final String email;
  final int freeRemaining;
  final int freeTotal;
  final int completedInterviews;
  final int bonusCredits;
  final bool verdictUnlocked;

  /// Null until readiness has loaded.
  final int? sessionsToVerdict;

  bool get progressLocked => completedInterviews == 0;
}
