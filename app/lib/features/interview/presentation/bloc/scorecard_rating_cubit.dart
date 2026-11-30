import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../domain/usecases/rate_scorecard.dart';
import 'scorecard_rating_state.dart';

final class ScorecardRatingCubit extends Cubit<ScorecardRatingState> {
  ScorecardRatingCubit({required this.sessionId, required this.rateScorecard})
    : super(const ScorecardRatingState());

  final String sessionId;
  final RateScorecard rateScorecard;

  Future<void> rate({required bool helpful}) async {
    if (state.sending) return;
    emit(state.copyWith(helpful: helpful, status: RatingStatus.sending));

    final result = await rateScorecard(
      RateScorecardParams(sessionId: sessionId, helpful: helpful),
    );
    if (isClosed) return;

    emit(state.copyWith(status: _status(result)));
  }

  Future<bool> comment(String text) async {
    final helpful = state.helpful;
    final trimmed = text.trim();
    if (state.sending || helpful == null || trimmed.isEmpty) return false;
    emit(state.copyWith(status: RatingStatus.sending));

    final result = await rateScorecard(
      RateScorecardParams(
        sessionId: sessionId,
        helpful: helpful,
        comment: trimmed,
      ),
    );
    if (isClosed) return false;

    final status = _status(result);
    final sent = status == RatingStatus.saved;
    emit(state.copyWith(status: status, commented: sent));
    return sent;
  }

  static RatingStatus _status(Result<void> result) => switch (result) {
    Success() => RatingStatus.saved,
    Failed() => RatingStatus.failed,
  };
}
