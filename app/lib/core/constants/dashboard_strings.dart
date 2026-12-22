abstract final class DashboardStrings {
  static const heroEyebrow = 'FLUTTER INTERVIEW READINESS';
  static const heroTitle = 'How interview-ready are you?';
  static const heroBody =
      'Take a real Flutter interview and a coding round. You get a readiness '
      'score and feedback on every answer, so you know exactly what to fix '
      'before the real thing.';
  static const heroButton = 'Check my readiness →';
  static const heroLink = 'How scoring works';
  static const stepsTitle = 'Your score builds in 3 steps';
  static const step1 = 'Theory interview';
  static const step1Body = 'Real interview questions, scored per answer';
  static const step2 = 'Coding & debug round';
  static const step2Body = 'Write code and find the bug in an editor';
  static const step3 = 'One more session of either';
  static const step3Body = 'Unlocks your full readiness verdict';

  static const overall = 'Overall';
  static const locked = 'locked';
  static const outOf100 = 'of 100';
  static const theory = 'Theory';
  static const coding = 'Coding';
  static const noScore = '—';
  static const notTaken = 'Not taken yet';
  static const earlyEstimate = 'Early estimate';
  static const partialTitle = 'One round left to unlock your score';
  static const estimateTitle = 'Your early readiness score';
  static const fullFeedback = 'See full feedback';

  static const startTheory = 'Start theory interview →';
  static const startCoding = 'Start coding round →';
  static const startInterview = 'Start interview →';

  static const loadFailed = "Couldn't load your readiness.";
  static const tryAgain = 'Try again';
  static const loading = 'Loading your readiness';

  static const sessionTitle = 'Start a session';
  static const sessionBody = 'Your level applies to both rounds.';
  static const levelLabel = 'Your level';

  static const theoryTitle = 'Theory interview';
  static const theoryBody =
      'Real questions from Flutter interviews, scored with feedback on every '
      'answer.';
  static const recommended = 'RECOMMENDED FOR YOU';
  static const reasonFirst =
      'The best first topic — the basics every interviewer asks.';
  static const reasonUnlocks =
      'Your first theory interview unlocks your overall score.';
  static const reasonUntried = "You haven't tried this topic yet.";
  static const chooseTopic = 'OR CHOOSE A TOPIC';
  static const notTried = 'Not tried yet';
  static const mixedTopics = 'Mixed topics';
  static const mixedTopicsBody = 'Three questions across this level.';

  static const codingTitle = 'Coding & debug';
  static const codingNew = 'NEW';
  static const codingBody =
      'Write a snippet and fix a broken screen in a real code editor.';
  static const codingWrite = '2 write-code questions';
  static const codingBug = '1 find-the-bug question';
  static const codingDevice = 'Best on a laptop';
  static const codingSoon = 'Coding rounds at this level are coming soon.';
  static const codePreviewFile = 'find_the_bug.dart';
  static const lastCoding = 'Your last coding round';

  static const recentTitle = 'Recent sessions';
  static const viewAll = 'View all';
  static const theoryTag = 'THEORY';
  static const codingTag = 'CODING';
  static const recentEmpty =
      'Your sessions show up here, with feedback on each answer.';

  static String unfinished(int count) =>
      '${_count(count, 'session')} ended before the last question, so '
      '${count == 1 ? "it wasn't" : "they weren't"} scored. Answer every '
      'question to get a score.';

  static const scoringTitle = 'How your readiness is scored';

  static const noteVerdict =
      'Your full readiness is unlocked. Pro is coming soon.';
  static const noteEnough = 'Enough to unlock your full readiness verdict.';
  static const noteShare = 'Share Mettle to earn a bonus session.';

  static String noteBonus(int count) =>
      'Includes ${_count(count, 'bonus session')} for sharing.';

  static String eyebrow(String level) =>
      'YOUR READINESS · ${level.toUpperCase()}';

  static String practise(String topic) => 'Practise $topic →';

  static String partialBody({
    required bool codingDone,
    required bool codingOffered,
    required bool countsEqually,
  }) {
    final equally = countsEqually ? ' — theory and coding count equally' : '';
    if (codingDone) {
      return "You've done a coding round. Take a theory interview to see your "
          'overall readiness$equally.';
    }
    if (!codingOffered) {
      return "You've done a theory interview. $codingSoon You'll need one to "
          'see your overall readiness.';
    }
    return "You've done a theory interview. Take a coding round to see your "
        'overall readiness$equally.';
  }

  static String estimateBody(int total, int left) =>
      'Based on ${_count(total, 'session')}. ${_count(left, 'more session')} '
      '${left == 1 ? 'gives' : 'give'} you your full verdict.';

  static String readyTitle(String level) =>
      "You're ready for $level Flutter interviews";

  static String developingTitle(String level) =>
      "You're getting there for $level interviews";

  static String needsWorkTitle(String level) =>
      "Let's build your $level interview basics";

  static String verdictBody(int total, int theory, int coding) =>
      'Based on ${_count(total, 'session')}: '
      '${_count(theory, 'theory interview')} and '
      '${_count(coding, 'coding round')}.';

  static String theoryWeaker(String? topic) => topic == null
      ? ' Theory is your weaker side.'
      : ' Theory is your weaker side — $topic pulled it down most.';

  static const codingWeaker = ' Coding is your weaker side.';

  static String interviews(int count) => _count(count, 'interview');

  static String rounds(int count) => _count(count, 'round');

  static String next(String step) => '$step — next';

  static String soon(String step) => '$step — coming soon';

  static String moreForVerdict(int count) =>
      '${_count(count, 'more session')} for your full verdict';

  static String ringLocked({required bool codingDone}) =>
      'Overall readiness locked, take a '
      '${codingDone ? 'theory interview' : 'coding round'} to unlock';

  static String ringScore(int score, String band, String level) =>
      'Overall readiness $score out of 100, $band for $level';

  static String tile(String side, String value, String detail) =>
      '$side, $value out of 100, $detail';

  static String emptyTile(String side) => '$side, not taken yet';

  static String needsWorkBand(int developingMin) =>
      '0–${developingMin - 1} Needs work';

  static String developingBand(int developingMin, int readyMin) =>
      '$developingMin–${readyMin - 1} Developing';

  static String readyBand(int readyMin) => '$readyMin+ Interview-ready';

  static String reasonLowest(int score) =>
      'Your lowest theory score so far ($score).';

  static String lastScore(int score) => 'Last score $score';

  static String sessionMeta(String date, {required int? questions}) =>
      questions == null
      ? '$date · theory interview'
      : '$date · ${_count(questions, 'question')}';

  static String openSession(String title, String meta, int score) =>
      '$title, $meta, score $score. Opens feedback.';

  static String daysAgo(int days) => '$days days ago';

  static String weights(int theory, int coding) => '$theory/$coding';

  static String weightsBody(int theory, int coding) => theory == coding
      ? 'Theory and coding count equally.'
      : 'Theory is $theory% of your score and coding is $coding%.';

  static String window(int count) => 'Last $count';

  static String windowBody(int count) =>
      'Each side uses your $count most recent sessions, so improvement shows '
      'quickly.';

  static String verdictAfter(int count) => '$count total';

  static String verdictAfterBody(int count) =>
      'Your full verdict appears after $count sessions, with at least one of '
      'each round.';

  static String _count(int count, String noun) =>
      count == 1 ? '1 $noun' : '$count ${noun}s';
}
