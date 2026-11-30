import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/feedback_kind.dart';
import '../repositories/settings_repository.dart';

class SendFeedbackParams {
  const SendFeedbackParams({required this.kind, required this.message});

  final FeedbackKind kind;
  final String message;
}

class SendFeedback implements UseCase<void, SendFeedbackParams> {
  const SendFeedback(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<void>> call(SendFeedbackParams params) =>
      _repository.sendFeedback(kind: params.kind, message: params.message);
}
