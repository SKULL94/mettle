import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/share_link.dart';
import '../../domain/entities/share_target.dart';
import '../models/share_link_model.dart';

abstract interface class ShareRemoteDataSource {
  Future<ShareLink> create(ShareTarget target);

  Future<void> revoke(String shareId);

  Future<void> claim(String ref);
}

final class ShareHttpDataSource implements ShareRemoteDataSource {
  const ShareHttpDataSource(this._client);

  final ApiClient _client;

  @override
  Future<ShareLink> create(ShareTarget target) async {
    final path = switch (target) {
      SessionShareTarget(:final sessionId) => ApiConstants.sessionShare(
        sessionId,
      ),
      InviteShareTarget() => ApiConstants.invite,
    };
    final json = await _client.postJson(path, const {});
    return ShareLinkModel.fromJson(json);
  }

  @override
  Future<void> revoke(String shareId) =>
      _client.delete(ApiConstants.share(shareId));

  @override
  Future<void> claim(String ref) =>
      _client.post(ApiConstants.referralClaim, {'ref': ref});
}
