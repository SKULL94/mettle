import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../interview/domain/entities/difficulty.dart';
import '../../../interview/domain/entities/interview_topic.dart';
import '../../../interview/domain/entities/session_config.dart';
import '../../../interview/domain/usecases/start_session.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../domain/entities/interview_setup.dart';
import '../../domain/entities/user_summary.dart';
import 'quick_start_state.dart';

final class QuickStartCubit extends Cubit<QuickStartState> {
  QuickStartCubit(this._startSession) : super(const QuickStartIdle());

  final StartSession _startSession;

  /// Starts a coding round. Interviews go through the Brief page instead.
  Future<void> startCoding(Level level) async {
    if (state is QuickStartStarting) return;
    emit(const QuickStartStarting());

    final result = await _startSession(
      SessionConfig(
        topic: InterviewTopic.mixed,
        questionCount: quickCheckQuestions,
        difficulty: Difficulty.fromId(level.id),
        round: SessionRound.coding,
      ),
    );
    if (isClosed) return;

    emit(switch (result) {
      Success(:final data) => QuickStartReady(data, SessionRound.coding),
      Failed(:final failure) => QuickStartFailed(failure.message),
    });
  }

  void reset() => emit(const QuickStartIdle());
}
