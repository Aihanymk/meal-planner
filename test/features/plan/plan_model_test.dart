import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/meal_slot.dart';
import 'package:meal_planner/features/plan/plan_entry.dart';
import 'package:meal_planner/features/plan/plan_model.dart';

final today = DateTime(2026, 12, 16);

PlanEntry draft({DateTime? date, MealSlot slot = MealSlot.breakfast}) =>
    PlanEntry(
      mealId: '5',
      mealName: 'Baursak',
      date: date ?? today,
      slot: slot,
      servings: 4,
    );

void main() {
  group('PlanModel', () {
    test(
      'items are sorted by day, then breakfast, lunch, dinner; days group them',
      () async {
        final model = PlanModel(FakePlanRepository(today: today));

        await model.load();

        expect(model.items.map((e) => e.id), ['1', '2', '3']);
        expect(model.days, hasLength(2));
        expect(model.days.first.$2.map((e) => e.slot), [
          MealSlot.breakfast,
          MealSlot.dinner,
        ]);
      },
    );

    test(
      'a new entry is added as the server returned it, in its place',
      () async {
        final model = PlanModel(FakePlanRepository(today: today));
        await model.load();

        final saved = await model.save(draft(slot: MealSlot.lunch));

        expect(saved.id, '4');
        expect(model.items.map((e) => e.id), ['1', '4', '2', '3']);
      },
    );

    test(
      'toggleCooked saves on the server and lowers the count to cook',
      () async {
        final model = PlanModel(FakePlanRepository(today: today));
        await model.load();
        expect(model.toCook, 3);

        await model.toggleCooked(model.items.first);

        expect(model.items.first.cooked, isTrue);
        expect(model.toCook, 2);
        expect(model.isBusy('1'), isFalse);
      },
    );

    test('delete removes the entry only after the server said yes', () async {
      final model = PlanModel(FakePlanRepository(today: today));
      await model.load();

      await model.delete(model.items.first);

      expect(model.items.map((e) => e.id), ['2', '3']);
    });

    test('a 401 ends the session through onUnauthorized', () async {
      var expired = 0;
      final model = PlanModel(
        FakePlanRepository(fail: true, failWith: const UnauthorizedException()),
        onUnauthorized: () => expired++,
      );

      await model.load();

      expect(expired, 1);
      expect(model.error, isA<UnauthorizedException>());
    });
  });
}
