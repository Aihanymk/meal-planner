import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/plan/plan_validators.dart';

void main() {
  group('validateServings', () {
    test(
      'empty asks',
      () => expect(validateServings(' '), 'How many servings?'),
    );

    test('not a whole number', () {
      expect(validateServings('1.5'), 'A whole number');
      expect(validateServings('two'), 'A whole number');
    });

    test('the range is 1 to 20', () {
      expect(validateServings('0'), 'At least 1');
      expect(validateServings('21'), 'At most 20');
      expect(validateServings('1'), isNull);
      expect(validateServings('20'), isNull);
    });
  });

  test('validateDay: required', () {
    expect(validateDay(null), 'Pick a day');
    expect(validateDay(DateTime(2026, 12, 16)), isNull);
  });
}
