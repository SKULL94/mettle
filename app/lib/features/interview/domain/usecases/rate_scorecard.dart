import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/interview_repository.dart';

class RateScorecardParams {
  const RateScorecardParams({
    required this.sessionId,
    required this.helpful,
    this.comment,
  });

  final String sessionId;
  final bool helpful;
  final String? comment;
}

class RateScorecard implements UseCase<void, RateScorecardParams> {
  const RateScorecard(this._repository);

  final InterviewRepository _repository;

  @override
  Future<Result<void>> call(RateScorecardParams params) =>
      _repository.rateScorecard(
        sessionId: params.sessionId,
        helpful: params.helpful,
        comment: params.comment,
      );
}
