import 'package:meal_planner/features/meals/meal.dart';
import 'package:meal_planner/features/meals/meals_cache.dart';

class MemoryMealsCache implements MealsCache {
  List<String>? categories;
  final Map<String, List<MealSummary>> byCategory = {};

  @override
  Future<void> saveCategories(List<String> categories) async =>
      this.categories = categories;

  @override
  Future<List<String>?> loadCategories() async => categories;

  @override
  Future<void> saveCategory(String category, List<MealSummary> meals) async =>
      byCategory[category] = meals;

  @override
  Future<List<MealSummary>?> loadCategory(String category) async =>
      byCategory[category];

  @override
  Future<List<MealSummary>> loadAll() async => [
    for (final list in byCategory.values) ...list,
  ];
}
