import '../../../../core/result/result.dart';
import '../../domain/entities/share_link.dart';
import '../../domain/entities/share_target.dart';
import '../../domain/repositories/share_repository.dart';
import '../datasources/share_remote_data_source.dart';
import 'failure_mapping.dart';

final class ShareRepositoryImpl implements ShareRepository {
  const ShareRepositoryImpl(this._remote);

  final ShareRemoteDataSource _remote;

  @override
  Future<Result<ShareLink>> createShare(ShareTarget target) =>
      guardRequest(() => _remote.create(target));

  @override
  Future<Result<void>> revokeShare(String shareId) =>
      guardRequest(() => _remote.revoke(shareId));
}
