import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/time_ago.dart';

void main() {
  final now = DateTime(2026, 12, 9, 12);

  test('minutes, hours, days', () {
    expect(timeAgo(now.subtract(const Duration(seconds: 20)), now), 'just now');
    expect(timeAgo(now.subtract(const Duration(minutes: 5)), now), '5 min ago');
    expect(timeAgo(now.subtract(const Duration(hours: 3)), now), '3 h ago');
    expect(
      timeAgo(now.subtract(const Duration(days: 1, hours: 2)), now),
      '1 day ago',
    );
    expect(timeAgo(now.subtract(const Duration(days: 4)), now), '4 days ago');
  });

  test('a time in the future (a wrong clock) is "just now"', () {
    expect(timeAgo(now.add(const Duration(hours: 1)), now), 'just now');
  });
}
