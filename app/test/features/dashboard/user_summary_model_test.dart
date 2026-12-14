import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/features/dashboard/data/models/user_summary_model.dart';
import 'package:mettle/features/dashboard/domain/entities/user_summary.dart';

void main() {
  test('interviews and coding rounds are counted apart', () {
    final summary = UserSummaryModel.fromJson(const {
      'completed_interviews': 4,
      'interview_count': 3,
    });

    expect(summary.completedInterviews, 4);
    expect(summary.interviewCount, 3);
    expect(summary.codingCount, 1);
  });

  test('an older server without the interview count still works', () {
    final summary = UserSummaryModel.fromJson(const {
      'completed_interviews': 4,
    });

    expect(summary.interviewCount, 4);
  });

  test('coding is offered once the server has questions for it', () {
    expect(UserSummaryModel.fromJson(const {}).offersCoding, isFalse);

    final summary = UserSummaryModel.fromJson(const {
      'coding_levels': ['easy', 'unknown'],
      'theory_score': 60,
      'coding_score': 80,
    });

    expect(summary.codingLevels, [Level.junior]);
    expect((summary.theoryScore, summary.codingScore), (60, 80));
  });
}
