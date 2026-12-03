import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';

Future<Result<T>> guardRequest<T>(Future<T> Function() request) async {
  try {
    return Success(await request());
  } on NetworkException catch (error) {
    return Failed(NetworkFailure(error.detail ?? AppStrings.serverUnreachable));
  } on ServerException catch (error) {
    final status = error.statusCode ?? 500;
    if (status >= 400 && status < 500) {
      return Failed(RejectedFailure(error.detail ?? AppStrings.serverError));
    }
    return Failed(ServerFailure(error.detail ?? AppStrings.serverError));
  } on Object {
    return const Failed(UnknownFailure());
  }
}
