import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/features/dashboard/data/models/user_summary_model.dart';

void main() {
  test('readiness is based on interviews, not coding rounds', () {
    final summary = UserSummaryModel.fromJson(const {
      'completed_interviews': 4,
      'interview_count': 3,
    });

    expect(summary.completedInterviews, 4);
    expect(summary.interviewCount, 3);
  });

  test('an older server without the interview count still works', () {
    final summary = UserSummaryModel.fromJson(const {
      'completed_interviews': 4,
    });

    expect(summary.interviewCount, 4);
  });
}
