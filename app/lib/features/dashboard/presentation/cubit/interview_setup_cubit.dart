import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../domain/entities/user_summary.dart';

const questionCounts = <int>[3, 5, 10];
const questionMinutes = <int, int>{3: 10, 5: 18, 10: 35};

/// Every free session is this long, whatever the level or topic. The API
/// enforces it too; longer sessions are shown as Pro.
const freeQuestionCount = 3;

bool isProQuestionCount(int count) => count > freeQuestionCount;
const quickCheckQuestions = 3;
const quickCheckMinutes = 10;

@immutable
final class InterviewSetup {
  const InterviewSetup({
    this.mode = InterviewMode.quickCheck,
    this.level = Level.mid,
    this.topicId,
    this.questionCount = freeQuestionCount,
    this.round = SessionRound.interview,
  });

  final InterviewMode mode;
  final Level level;
  final String? topicId;
  final int questionCount;
  final SessionRound round;

  bool get isQuickCheck => mode == InterviewMode.quickCheck;

  bool get canContinue => isQuickCheck || topicId != null;

  int get effectiveCount => isQuickCheck
      ? quickCheckQuestions
      : (isProQuestionCount(questionCount) ? freeQuestionCount : questionCount);

  int get minutes => questionMinutes[effectiveCount] ?? quickCheckMinutes;

  InterviewSetup copyWith({
    InterviewMode? mode,
    Level? level,
    String? topicId,
    int? questionCount,
    SessionRound? round,
  }) {
    return InterviewSetup(
      mode: mode ?? this.mode,
      level: level ?? this.level,
      topicId: topicId ?? this.topicId,
      questionCount: questionCount ?? this.questionCount,
      round: round ?? this.round,
    );
  }
}

final class InterviewSetupCubit extends Cubit<InterviewSetup> {
  InterviewSetupCubit()
    : super(InterviewSetup(level: _storedLevel(), round: _storedRound()));

  static Level _storedLevel() =>
      Level.fromId(sl<AppPreferences>().level() ?? Level.fallback.id);

  static SessionRound _storedRound() =>
      sl<AppPreferences>().round() == SessionRound.coding.name
      ? SessionRound.coding
      : SessionRound.interview;

  void setRound(SessionRound round) {
    emit(state.copyWith(round: round));
    unawaited(sl<AppPreferences>().setRound(round.name));
  }

  void setMode(InterviewMode mode) => emit(state.copyWith(mode: mode));

  void setLevel(Level level) {
    emit(state.copyWith(level: level));
    unawaited(sl<AppPreferences>().setLevel(level.id));
  }

  void setTopic(String topicId) =>
      emit(state.copyWith(mode: InterviewMode.topic, topicId: topicId));

  void setQuestionCount(int count) =>
      emit(state.copyWith(questionCount: count));
}
