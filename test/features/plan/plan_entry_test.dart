import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/json_field_exception.dart';
import 'package:meal_planner/features/plan/meal_slot.dart';
import 'package:meal_planner/features/plan/plan_entry.dart';

import '../../fixtures/plan_json.dart';

void main() {
  group('PlanEntry', () {
    test('fromJson reads MockAPI: id as a string, servings, slot, cooked', () {
      final entry = PlanEntry.fromJson(planJson());

      expect(entry.id, '7');
      expect(entry.slot, MealSlot.dinner);
      expect(entry.servings, 3);
      expect(entry.cooked, isFalse);
      expect(entry.date, DateTime(2026, 12, 16));
    });

    test('servings sent as 3.0 still read as the int 3', () {
      final entry = PlanEntry.fromJson(planJson()..['servings'] = 3.0);

      expect(entry.servings, 3);
    });

    test('an unknown slot names the field', () {
      expect(
        () => PlanEntry.fromJson(planJson()..['slot'] = 'brunch'),
        throwsA(
          isA<JsonFieldException>().having((e) => e.field, 'field', 'slot'),
        ),
      );
    });

    test('toJson → fromJson gives the same entry; the date is day-only', () {
      final entry = PlanEntry.fromJson(planJson());

      final back = PlanEntry.fromJson(entry.toJson());

      expect(back.toJson(), entry.toJson());
      expect(entry.toJson()['date'], '2026-12-16T00:00:00.000');
    });
  });
}
