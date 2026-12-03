import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/share_repository.dart';

class RevokeShare implements UseCase<void, String> {
  const RevokeShare(this._repository);

  final ShareRepository _repository;

  @override
  Future<Result<void>> call(String shareId) => _repository.revokeShare(shareId);
}
