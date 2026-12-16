import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/readiness.dart';
import '../entities/user_summary.dart';
import '../repositories/dashboard_repository.dart';

final class GetReadiness implements UseCase<Readiness, Level> {
  const GetReadiness(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Result<Readiness>> call(Level params) =>
      _repository.getReadiness(params);
}
