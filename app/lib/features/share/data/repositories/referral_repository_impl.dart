import '../../../../core/result/result.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../domain/entities/pending_referral.dart';
import '../../domain/repositories/referral_repository.dart';
import '../datasources/share_remote_data_source.dart';
import 'failure_mapping.dart';

final class ReferralRepositoryImpl implements ReferralRepository {
  const ReferralRepositoryImpl(this._remote, this._prefs);

  final ShareRemoteDataSource _remote;
  final AppPreferences _prefs;

  @override
  PendingReferral? pendingReferral() {
    final ref = _prefs.pendingRef();
    final savedAt = _prefs.pendingRefSavedAt();
    if (ref == null || savedAt == null) return null;
    return PendingReferral(ref: ref, savedAt: savedAt);
  }

  @override
  Future<void> savePendingReferral(String ref) =>
      _prefs.setPendingRef(ref, DateTime.now());

  @override
  Future<void> clearPendingReferral() => _prefs.clearPendingRef();

  @override
  Future<Result<void>> claim(String ref) =>
      guardRequest(() => _remote.claim(ref));
}
