import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/meals/fake_meals_repository.dart';
import 'package:meal_planner/features/meals/meals_model.dart';
import 'package:meal_planner/features/meals/meals_screen.dart';
import 'package:provider/provider.dart';

Widget screenWith(MealsModel model) => MaterialApp(
  home: ChangeNotifierProvider.value(value: model, child: const MealsScreen()),
);

void main() {
  testWidgets('recipes: offline error, then Retry shows loading', (
    tester,
  ) async {
    const delay = Duration(milliseconds: 100);
    final model = MealsModel(FakeMealsRepository(fail: true, delay: delay));

    unawaited(model.load());
    await tester.pumpWidget(screenWith(model));
    await tester.pump(delay);

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(delay);
    expect(find.text('No connection'), findsOneWidget);
  });

  testWidgets('recipes: the chips and the list from the fake', (tester) async {
    final model = MealsModel(FakeMealsRepository(), category: 'Breakfast');

    await tester.pumpWidget(screenWith(model));
    await model.start();
    await tester.pump();

    expect(find.widgetWithText(ChoiceChip, 'Dessert'), findsOneWidget);
    expect(find.text('Oat porridge with apple'), findsOneWidget);
    expect(find.text('Scrambled eggs on toast'), findsOneWidget);
  });
}
