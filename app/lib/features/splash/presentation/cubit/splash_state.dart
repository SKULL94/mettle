sealed class SplashState {
  const SplashState();
}

final class SplashWarmingUp extends SplashState {
  const SplashWarmingUp();
}

final class SplashReady extends SplashState {
  const SplashReady({required this.signedIn});

  final bool signedIn;
}
