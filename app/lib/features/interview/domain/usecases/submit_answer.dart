import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/interview_repository.dart';

class SubmitAnswerParams {
  const SubmitAnswerParams({
    required this.sessionId,
    required this.turnId,
    required this.answer,
    this.explanation = '',
    this.isCode = false,
  });

  final String sessionId;
  final String turnId;
  final String answer;
  final String explanation;
  final bool isCode;
}

class SubmitAnswer implements UseCase<void, SubmitAnswerParams> {
  const SubmitAnswer(this._repository);

  final InterviewRepository _repository;

  @override
  Future<Result<void>> call(SubmitAnswerParams params) =>
      _repository.submitAnswer(
        sessionId: params.sessionId,
        turnId: params.turnId,
        answer: params.answer,
        explanation: params.explanation,
        isCode: params.isCode,
      );
}
