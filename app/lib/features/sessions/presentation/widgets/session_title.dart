import '../../../../core/constants/app_strings.dart';
import '../../../interview/domain/entities/interview_topic.dart';
import '../../../interview/presentation/widgets/topic_label.dart';
import '../../domain/entities/session_summary.dart';

String sessionTitle(SessionSummary session) => session.isCoding
    ? AppStrings.codingRound
    : topicLabel(InterviewTopic.fromId(session.topic));
