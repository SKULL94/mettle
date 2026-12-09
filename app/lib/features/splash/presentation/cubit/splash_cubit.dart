import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import 'splash_state.dart';

final class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._preferences, this._auth) : super(const SplashWarmingUp());

  final AppPreferences _preferences;
  final AuthRepository _auth;

  Future<void> warmUp() async {
    try {
      await _preferences.deviceId();
      final viaGoogle = _preferences.googleRedirectPending();
      if (viaGoogle) await _preferences.setGoogleRedirectPending(false);

      if (isClosed) return;
      final user = _auth.currentUser;
      emit(
        SplashReady(
          signedIn: user != null,
          viaGoogle: viaGoogle,
          newAccount: user?.isNewAccount ?? false,
        ),
      );
    } on Object catch (error) {
      if (isClosed) return;
      emit(SplashFailed('${AppStrings.bootstrapFailed} $error'));
    }
  }

  Future<void> retry() async {
    emit(const SplashWarmingUp());
    await warmUp();
  }
}
