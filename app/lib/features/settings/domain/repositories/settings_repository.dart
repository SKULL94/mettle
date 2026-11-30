import '../../../../core/result/result.dart';
import '../entities/app_theme_mode.dart';
import '../entities/feedback_kind.dart';

abstract interface class SettingsRepository {
  Future<AppThemeMode> themeMode();

  Future<Result<void>> setThemeMode(AppThemeMode mode);

  Future<Result<void>> clearSessions();

  Future<Result<void>> deleteAccount();

  Future<Result<void>> sendFeedback({
    required FeedbackKind kind,
    required String message,
  });
}
