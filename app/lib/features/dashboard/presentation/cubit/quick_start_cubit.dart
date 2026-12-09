import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../interview/domain/entities/difficulty.dart';
import '../../../interview/domain/entities/interview_topic.dart';
import '../../../interview/domain/entities/session_config.dart';
import '../../../interview/domain/usecases/start_session.dart';
import '../../domain/entities/user_summary.dart';
import 'interview_setup_cubit.dart';
import 'quick_start_state.dart';

final class QuickStartCubit extends Cubit<QuickStartState> {
  QuickStartCubit(this._startSession) : super(const QuickStartIdle());

  final StartSession _startSession;

  Future<void> start(Level level) async {
    if (state is QuickStartStarting) return;
    emit(const QuickStartStarting());

    final result = await _startSession(
      SessionConfig(
        topic: InterviewTopic.mixed,
        questionCount: quickCheckQuestions,
        difficulty: Difficulty.fromId(level.id),
      ),
    );
    if (isClosed) return;

    emit(switch (result) {
      Success(:final data) => QuickStartReady(data),
      Failed(:final failure) => QuickStartFailed(failure.message),
    });
  }

  void reset() => emit(const QuickStartIdle());
}
