import '../../../../core/result/result.dart';
import '../entities/pending_referral.dart';

abstract interface class ReferralRepository {
  PendingReferral? pendingReferral();

  Future<void> savePendingReferral(String ref);

  Future<void> clearPendingReferral();

  Future<Result<void>> claim(String ref);
}
