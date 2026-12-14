sealed class InterviewEvent {
  const InterviewEvent();
}

final class InterviewStarted extends InterviewEvent {
  const InterviewStarted();
}

final class AnswerSubmitted extends InterviewEvent {
  const AnswerSubmitted(
    this.answer, {
    this.explanation = '',
    this.isCode = false,
  });

  final String answer;
  final String explanation;
  final bool isCode;
}

final class QuestionSkipped extends InterviewEvent {
  const QuestionSkipped();
}

final class InterviewRetried extends InterviewEvent {
  const InterviewRetried();
}
