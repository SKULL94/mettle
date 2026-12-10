import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/interview_topic.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/scorecard.dart';

String topicLabel(InterviewTopic topic) => topic.label;

String followUpReasonLabel(FollowUpReason reason) => switch (reason) {
  FollowUpReason.depth => AppStrings.reasonDepth,
  FollowUpReason.correctness => AppStrings.reasonCorrectness,
  FollowUpReason.clarity => AppStrings.reasonClarity,
  FollowUpReason.structure => AppStrings.reasonStructure,
  FollowUpReason.edgeCases => AppStrings.reasonEdgeCases,
  FollowUpReason.readability => AppStrings.reasonReadability,
  FollowUpReason.flutterIdioms => AppStrings.reasonFlutterIdioms,
};

String scorecardTitle(Scorecard scorecard) =>
    scorecard.isCoding ? AppStrings.codingRound : topicLabel(scorecard.topic);

String practiceLabel(Scorecard scorecard) => scorecard.isCoding
    ? AppStrings.practiseAgain
    : AppStrings.practiceTopic(topicLabel(scorecard.topic));
