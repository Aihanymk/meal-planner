import 'meal.dart';

abstract interface class MealsCache {
  Future<void> saveCategories(List<String> categories);

  Future<List<String>?> loadCategories();

  Future<void> saveCategory(String category, List<MealSummary> meals);

  Future<List<MealSummary>?> loadCategory(String category);

  Future<DateTime?> savedAt(String category);

  Future<List<MealSummary>> loadAll();
}
