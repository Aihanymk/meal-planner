import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/plan/dish_photo_model.dart';
import 'package:meal_planner/features/plan/fake_plan_repository.dart';
import 'package:meal_planner/features/plan/plan_model.dart';
import 'package:meal_planner/features/plan/plan_screen.dart';
import 'package:provider/provider.dart';

import '../../fakes/memory_dish_photos.dart';

Widget screenWith(PlanModel model, {VoidCallback? onFindRecipe}) => MaterialApp(
  home: MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: model),
      ChangeNotifierProvider(
        create: (_) => DishPhotoModel(model, MemoryDishPhotos()),
      ),
    ],
    child: PlanScreen(onFindRecipe: onFindRecipe ?? () {}),
  ),
);

void main() {
  testWidgets('my week: 503 shows the status and a working Retry', (
    tester,
  ) async {
    const delay = Duration(milliseconds: 100);
    final model = PlanModel(
      FakePlanRepository(
        fail: true,
        failWith: const ServerException(503),
        delay: delay,
      ),
    );

    unawaited(model.load());
    await tester.pumpWidget(screenWith(model));
    await tester.pump(delay);

    expect(find.text('Server error (503)'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(delay);
    expect(find.text('Server error (503)'), findsOneWidget);
  });

  testWidgets('an empty week offers to find a recipe', (tester) async {
    var asked = 0;
    final model = PlanModel(FakePlanRepository(empty: true));

    await tester.pumpWidget(screenWith(model, onFindRecipe: () => asked++));
    await model.load();
    await tester.pump();

    await tester.tap(find.text('Find a recipe'));
    expect(asked, 1);
  });

  testWidgets('entries are listed under their day', (tester) async {
    final model = PlanModel(FakePlanRepository());

    await tester.pumpWidget(screenWith(model));
    await model.load();
    await tester.pump();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Chicken plov'), findsOneWidget);
  });
}
