import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/plan/day_format.dart';

void main() {
  final today = DateTime(2026, 12, 16, 21, 30);

  test('today, tomorrow and yesterday by calendar day, not by hours', () {
    expect(formatDay(DateTime(2026, 12, 16), today: today), 'Today');
    expect(formatDay(DateTime(2026, 12, 17), today: today), 'Tomorrow');
    expect(
      formatDay(DateTime(2026, 12, 15, 23, 59), today: today),
      'Yesterday',
    );
  });

  test('other days: weekday, day, month', () {
    expect(formatDay(DateTime(2026, 12, 21), today: today), 'Mon 21 Dec');
    expect(isoDay(DateTime(2027, 1, 5)), '2027-01-05');
  });
}
