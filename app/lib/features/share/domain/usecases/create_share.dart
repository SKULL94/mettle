import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/share_link.dart';
import '../entities/share_target.dart';
import '../repositories/share_repository.dart';

class CreateShare implements UseCase<ShareLink, ShareTarget> {
  const CreateShare(this._repository);

  final ShareRepository _repository;

  @override
  Future<Result<ShareLink>> call(ShareTarget target) =>
      _repository.createShare(target);
}
