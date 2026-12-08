import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/json_field_exception.dart';
import 'package:meal_planner/features/meals/meal.dart';
import 'package:meal_planner/features/meals/meal_text.dart';

import '../../fixtures/meal_json.dart';

void main() {
  group('Meal.fromJson', () {
    test(
      'flat strIngredientN/strMeasureN become a list; empty slots are skipped',
      () {
        final meal = Meal.fromJson(plovJson());

        expect(meal.ingredients.map((i) => i.name), [
          'Chicken',
          'Rice',
          'Onion',
        ]);
        expect(meal.ingredients[1].measure, '2 cups (≈ 600 ₸)');
        expect(meal.ingredients[2].measure, '');
      },
    );

    test('steps: one per non-empty line', () {
      final meal = Meal.fromJson(plovJson());

      expect(meal.steps, [
        'Fry the onion.',
        'Add the rice.',
        'Cook 25 minutes.',
      ]);
    });

    test('a number where the id should be names the field', () {
      final json = plovJson()..['idMeal'] = 52771;

      expect(
        () => Meal.fromJson(json),
        throwsA(
          isA<JsonFieldException>().having((e) => e.field, 'field', 'idMeal'),
        ),
      );
    });
  });

  test(
    'mealAsText: title, ingredients with measures, numbered steps, video',
    () {
      final text = mealAsText(Meal.fromJson(plovJson()));

      expect(text, startsWith('Chicken plov\nChicken · Uzbek'));
      expect(text, contains('- 500 g Chicken'));
      expect(text, contains('- Onion'));
      expect(text, contains('3. Cook 25 minutes.'));
      expect(text, endsWith('Video: https://www.youtube.com/watch?v=abc'));
    },
  );
}
