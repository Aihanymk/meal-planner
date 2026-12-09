import 'meal.dart';

typedef MealsResult = ({
  List<MealSummary> items,
  bool fromCache,
  DateTime? savedAt,
});

abstract interface class MealsRepository {
  Future<List<String>> categories();

  Future<MealsResult> browse({String query = '', required String category});

  Future<Meal> meal(String id);
}
