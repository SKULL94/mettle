import '../../../../core/constants/app_strings.dart';
import '../../../interview/domain/entities/interview_topic.dart';
import '../../../interview/presentation/widgets/topic_label.dart';
import '../../domain/entities/session_summary.dart';

String sessionTitle(SessionSummary session) => switch (session) {
  SessionSummary(isCoding: true, :final level?) => AppStrings.codingRoundAt(
    level.seniority,
  ),
  SessionSummary(isCoding: true) => AppStrings.codingRound,
  _ => topicLabel(InterviewTopic.fromId(session.topic)),
};
