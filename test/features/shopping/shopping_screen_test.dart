import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/meals/fake_meals_repository.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/plan_model.dart';
import 'package:meal_planner/features/shopping/shopping_model.dart';
import 'package:meal_planner/features/shopping/shopping_screen.dart';
import 'package:provider/provider.dart';

import '../../fakes/memory_key_value_store.dart';

void main() {
  testWidgets('shopping: items from the plan, a tap ticks one', (tester) async {
    final plan = PlanModel(FakePlanRepository());
    final shopping = ShoppingModel(
      plan,
      FakeMealsRepository(),
      MemoryKeyValueStore(),
    );
    await plan.load();
    await shopping.load();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: shopping,
          child: ShoppingScreen(onPlanMeal: () {}),
        ),
      ),
    );

    final left = shopping.left;
    expect(find.text('Shopping list · $left left'), findsOneWidget);

    await tester.tap(find.text(shopping.items.first.name));
    await tester.pump();

    expect(find.text('Shopping list · ${left - 1} left'), findsOneWidget);
  });

  testWidgets('shopping: an empty week offers to plan a meal', (tester) async {
    var asked = 0;
    final plan = PlanModel(FakePlanRepository(empty: true));
    final shopping = ShoppingModel(
      plan,
      FakeMealsRepository(),
      MemoryKeyValueStore(),
    );
    await plan.load();
    await shopping.load();

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: shopping,
          child: ShoppingScreen(onPlanMeal: () => asked++),
        ),
      ),
    );
    await tester.tap(find.text('Plan a meal'));

    expect(asked, 1);
  });
}
