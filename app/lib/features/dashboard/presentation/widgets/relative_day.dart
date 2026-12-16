import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';

/// "Today", "2 days ago", then the date after a week.
String relativeDay(DateTime when) {
  final days = _daysSince(when);
  return switch (days) {
    <= 0 => AppStrings.today,
    1 => AppStrings.yesterday,
    < 7 => DashboardStrings.daysAgo(days),
    _ => '${when.day} ${AppStrings.monthsShort[when.month - 1]}',
  };
}

/// [relativeDay] for the middle of a line, which keeps month names as they are.
String relativeDayInline(DateTime when) {
  final label = relativeDay(when);
  return _daysSince(when) < 7 ? label.toLowerCase() : label;
}

int _daysSince(DateTime when) {
  final now = DateTime.now();
  return DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(when.year, when.month, when.day)).inDays;
}
