import 'package:meal_planner/features/plan/dish_photos.dart';

class MemoryDishPhotos implements DishPhotos {
  final Map<String, String> paths = {};

  @override
  Future<String?> pathFor(String planId) async => paths[planId];

  @override
  Future<String> save(String planId, String sourcePath) async =>
      paths[planId] = 'saved/$sourcePath';

  @override
  Future<void> remove(String planId) async => paths.remove(planId);
}
