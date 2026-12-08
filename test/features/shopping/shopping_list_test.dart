import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/meals/meal.dart';
import 'package:meal_planner/features/plan/meal_slot.dart';
import 'package:meal_planner/features/plan/plan_entry.dart';
import 'package:meal_planner/features/shopping/shopping_list.dart';

PlanEntry planned(String mealId, {int servings = 1, bool cooked = false}) =>
    PlanEntry(
      id: mealId,
      mealId: mealId,
      mealName: 'meal $mealId',
      date: DateTime(2026, 12, 16),
      slot: MealSlot.dinner,
      servings: servings,
      cooked: cooked,
    );

const plov = Meal(
  id: 'p',
  name: 'Plov',
  ingredients: [Ingredient('Rice', '2 cups'), Ingredient('Onion', '1')],
);
const soup = Meal(
  id: 's',
  name: 'Soup',
  ingredients: [Ingredient(' onion ', '2'), Ingredient('Noodles', '')],
);

void main() {
  test('the same ingredient from two recipes is one item with both uses', () {
    final result = buildShoppingList(
      [planned('p', servings: 3), planned('s')],
      {'p': plov, 's': soup},
    );

    expect(result.items.map((i) => i.name), ['Noodles', 'Onion', 'Rice']);
    final onion = result.items[1];
    expect(onion.uses, ['1 · Plov (×3)', '2 · Soup (×1)']);
    expect(result.items.first.uses, ['Soup (×1)']);
  });

  test('cooked meals are not on the list', () {
    final result = buildShoppingList(
      [planned('p', cooked: true), planned('s')],
      {'p': plov, 's': soup},
    );

    expect(result.items.map((i) => i.name), isNot(contains('Rice')));
  });

  test('a planned recipe that is missing is counted, not a crash', () {
    final result = buildShoppingList(
      [planned('p'), planned('gone')],
      {'p': plov},
    );

    expect(result.missing, 1);
    expect(result.items, hasLength(2));
  });
}
