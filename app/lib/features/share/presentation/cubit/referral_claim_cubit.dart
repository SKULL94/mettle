import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/referral_claim_outcome.dart';
import '../../domain/usecases/claim_pending_referral.dart';

final class ReferralClaimCubit extends Cubit<ReferralClaimOutcome?> {
  ReferralClaimCubit(this._claimPendingReferral) : super(null);

  final ClaimPendingReferral _claimPendingReferral;

  Future<void> claim() async {
    final result = await _claimPendingReferral(const NoParams());
    if (isClosed) return;
    if (result case Success(:final data)) emit(data);
  }
}
