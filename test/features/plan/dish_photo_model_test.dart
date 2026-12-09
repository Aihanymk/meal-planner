import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/plan/dish_photo_model.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/plan_model.dart';

import '../../fakes/memory_dish_photos.dart';

void main() {
  group('DishPhotoModel', () {
    test(
      'after the plan loads, entries with a saved photo have its path',
      () async {
        final photos = MemoryDishPhotos()..paths['2'] = 'plov.jpg';
        final plan = PlanModel(FakePlanRepository());
        final model = DishPhotoModel(plan, photos);

        await plan.load();
        await model.load();

        expect(model.pathFor('2'), 'plov.jpg');
        expect(model.pathFor('1'), isNull);
        expect(model.pathFor(null), isNull);
      },
    );

    test('a new photo shows at once; remove deletes it', () async {
      final photos = MemoryDishPhotos();
      final plan = PlanModel(FakePlanRepository());
      final model = DishPhotoModel(plan, photos);
      await plan.load();

      await model.setPhoto('1', 'camera.jpg');
      expect(model.pathFor('1'), 'saved/camera.jpg');

      await model.remove('1');
      expect(model.pathFor('1'), isNull);
      expect(photos.paths, isEmpty);
    });
  });
}
