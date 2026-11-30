import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/entities/feedback_kind.dart';
import '../../domain/usecases/clear_sessions.dart';
import '../../domain/usecases/delete_account.dart';
import '../../domain/usecases/get_theme_mode.dart';
import '../../domain/usecases/send_feedback.dart';
import '../../domain/usecases/set_theme_mode.dart';

final class SettingsCubit extends Cubit<AppThemeMode> {
  SettingsCubit(
    this._getThemeMode,
    this._setThemeMode,
    this._clearSessions,
    this._deleteAccount,
    this._sendFeedback,
  ) : super(AppThemeMode.system);

  final GetThemeMode _getThemeMode;
  final SetThemeMode _setThemeMode;
  final ClearSessions _clearSessions;
  final DeleteAccount _deleteAccount;
  final SendFeedback _sendFeedback;

  Future<void> load() async {
    final result = await _getThemeMode(const NoParams());
    if (isClosed) return;

    if (result case Success(:final data)) emit(data);
  }

  Future<void> selectThemeMode(AppThemeMode mode) async {
    if (mode == state) return;

    final result = await _setThemeMode(mode);
    if (isClosed) return;

    if (result is Success<void>) emit(mode);
  }

  Future<bool> clearSessions() async {
    final result = await _clearSessions(const NoParams());
    return result is Success<void>;
  }

  Future<bool> deleteAccount() async {
    final result = await _deleteAccount(const NoParams());
    return result is Success<void>;
  }

  Future<String?> sendFeedback(FeedbackKind kind, String message) async {
    final result = await _sendFeedback(
      SendFeedbackParams(kind: kind, message: message.trim()),
    );
    return switch (result) {
      Success() => null,
      Failed(:final failure) => failure.message,
    };
  }
}
