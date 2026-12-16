import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../domain/entities/user_summary.dart';
import '../../domain/usecases/get_readiness.dart';
import 'readiness_state.dart';

final class ReadinessCubit extends Cubit<ReadinessState> {
  ReadinessCubit(this._getReadiness, this._preferences)
    : super(ReadinessLoading(_storedLevel(_preferences)));

  final GetReadiness _getReadiness;
  final AppPreferences _preferences;

  var _request = 0;

  static Level _storedLevel(AppPreferences preferences) =>
      Level.fromId(preferences.level() ?? Level.fallback.id);

  Future<void> load() async {
    final level = state.level;
    final request = ++_request;
    if (state is ReadinessFailed) emit(ReadinessLoading(level));

    final result = await _getReadiness(level);
    // A newer request, or a level picked since, wins.
    if (isClosed || request != _request) return;

    switch (result) {
      case Success(:final data):
        emit(ReadinessLoaded(level, data));
      case Failed() when state is! ReadinessLoaded:
        emit(ReadinessFailed(level));
      case Failed():
        break;
    }
  }

  Future<void> setLevel(Level level) async {
    if (level == state.level) return;
    emit(ReadinessLoading(level, readiness: state.readiness));
    unawaited(_preferences.setLevel(level.id));
    await load();
  }

  void reset() {
    _request++;
    emit(ReadinessLoading(_storedLevel(_preferences)));
  }
}
