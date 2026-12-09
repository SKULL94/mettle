sealed class SplashState {
  const SplashState();
}

final class SplashWarmingUp extends SplashState {
  const SplashWarmingUp();
}

final class SplashReady extends SplashState {
  const SplashReady({
    required this.signedIn,
    this.viaGoogle = false,
    this.newAccount = false,
  });

  final bool signedIn;
  final bool viaGoogle;
  final bool newAccount;
}

final class SplashFailed extends SplashState {
  const SplashFailed(this.message);

  final String message;
}
