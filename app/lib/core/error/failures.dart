import '../constants/app_strings.dart';

sealed class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = AppStrings.serverError]);
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = AppStrings.serverUnreachable]);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = AppStrings.cacheError]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = AppStrings.sessionNotFound]);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = AppStrings.unknownError]);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = AppStrings.authFailed]);
}

final class AuthCancelledFailure extends Failure {
  const AuthCancelledFailure([super.message = AppStrings.authCancelled]);
}

final class AuthRedirectingFailure extends Failure {
  const AuthRedirectingFailure([super.message = AppStrings.authRedirecting]);
}

final class RejectedFailure extends Failure {
  const RejectedFailure([super.message = AppStrings.serverError]);
}
