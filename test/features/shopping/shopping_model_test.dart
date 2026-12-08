import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/meals/fake_meals_repository.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/plan_model.dart';
import 'package:meal_planner/features/shopping/shopping_model.dart';

import '../../fakes/memory_key_value_store.dart';

void main() {
  group('ShoppingModel', () {
    test('follows the plan: loading the week builds the list', () async {
      final plan = PlanModel(FakePlanRepository());
      final shopping = ShoppingModel(
        plan,
        FakeMealsRepository(),
        MemoryKeyValueStore(),
      );

      await plan.load();
      await shopping.load();

      final names = shopping.items.map((i) => i.name);
      expect(names, containsAll(['Oats', 'Rice', 'Garlic']));
      expect(names, isNot(contains('Yeast')));
    });

    test('a tick is saved and survives a new model', () async {
      final store = MemoryKeyValueStore();
      final plan = PlanModel(FakePlanRepository());
      await plan.load();
      final first = ShoppingModel(plan, FakeMealsRepository(), store);
      await first.load();
      final rice = first.items.firstWhere((i) => i.name == 'Rice');

      await first.toggle(rice);
      final second = ShoppingModel(plan, FakeMealsRepository(), store);
      await second.load();

      expect(second.isTicked(rice), isTrue);
      expect(second.left, first.items.length - 1);
    });
  });
}
