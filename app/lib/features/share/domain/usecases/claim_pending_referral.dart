import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/referral_claim_outcome.dart';
import '../repositories/referral_repository.dart';

class ClaimPendingReferral implements UseCase<ReferralClaimOutcome, NoParams> {
  ClaimPendingReferral(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ReferralRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<ReferralClaimOutcome>> call(NoParams params) async {
    final pending = _repository.pendingReferral();
    if (pending == null) {
      return const Success(ReferralClaimOutcome.nothingSaved);
    }

    if (pending.isExpiredAt(_now())) {
      await _repository.clearPendingReferral();
      return const Success(ReferralClaimOutcome.expired);
    }

    final result = await _repository.claim(pending.ref);
    switch (result) {
      case Success():
        await _repository.clearPendingReferral();
        return const Success(ReferralClaimOutcome.claimed);
      case Failed(failure: RejectedFailure()):
        await _repository.clearPendingReferral();
        return const Success(ReferralClaimOutcome.rejected);
      case Failed():
        return const Success(ReferralClaimOutcome.retryLater);
    }
  }
}
