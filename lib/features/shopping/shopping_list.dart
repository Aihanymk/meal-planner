import '../meals/meal.dart';
import '../plan/plan_entry.dart';
import 'shopping_item.dart';

({List<ShoppingItem> items, int missing}) buildShoppingList(
  List<PlanEntry> entries,
  Map<String, Meal> meals,
) {
  final byKey = <String, (String, List<String>)>{};
  var missing = 0;
  for (final entry in entries) {
    if (entry.cooked) continue;
    final meal = meals[entry.mealId];
    if (meal == null) {
      missing++;
      continue;
    }
    for (final ingredient in meal.ingredients) {
      final key = ShoppingItem.keyOf(ingredient.name);
      final use = [
        if (ingredient.measure.isNotEmpty) ingredient.measure,
        '${meal.name} (×${entry.servings})',
      ].join(' · ');
      final found = byKey[key];
      if (found == null) {
        byKey[key] = (ingredient.name, [use]);
      } else {
        found.$2.add(use);
      }
    }
  }
  final items = [
    for (final (name, uses) in byKey.values)
      ShoppingItem(name: name, uses: uses),
  ]..sort((a, b) => a.key.compareTo(b.key));
  return (items: items, missing: missing);
}
