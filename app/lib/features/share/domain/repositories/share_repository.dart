import '../../../../core/result/result.dart';
import '../entities/share_link.dart';
import '../entities/share_target.dart';

abstract interface class ShareRepository {
  Future<Result<ShareLink>> createShare(ShareTarget target);

  Future<Result<void>> revokeShare(String shareId);
}
