import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meals/fake_meals_repository.dart';
import 'package:meal_planner/features/meals/meal.dart';
import 'package:meal_planner/features/meals/meals_model.dart';
import 'package:meal_planner/features/meals/meals_repository.dart';

class ManualMealsRepository implements MealsRepository {
  final Map<String, Completer<MealsResult>> pending = {};

  @override
  Future<List<String>> categories() async => ['Beef', 'Chicken'];

  @override
  Future<MealsResult> browse({String query = '', required String category}) =>
      (pending[query] = Completer<MealsResult>()).future;

  @override
  Future<Meal> meal(String id) => throw UnimplementedError();

  // `!`: the test answers only a query it has asked, so the completer exists.
  void answer(String query, List<String> names) => pending[query]!.complete((
    items: [for (final n in names) MealSummary(id: n, name: n)],
    fromCache: false,
    savedAt: null,
  ));
}

void main() {
  group('MealsModel', () {
    test(
      'a slow answer to an older query never overwrites a newer one',
      () async {
        final repo = ManualMealsRepository();
        final model = MealsModel(repo);

        final slow = model.search('chi');
        final fast = model.search('chick');
        repo.answer('chick', ['Chicken plov']);
        await fast;
        repo.answer('chi', ['Chilli', 'Chicken plov']);
        await slow;

        expect(model.items.map((m) => m.name), ['Chicken plov']);
        expect(model.loading, isFalse);
      },
    );

    test('no connection → error, loading off', () async {
      final model = MealsModel(FakeMealsRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });

    test('start loads the chips, then the default category', () async {
      final model = MealsModel(FakeMealsRepository(), category: 'Dessert');

      await model.start();

      expect(model.categories, contains('Dessert'));
      expect(model.items.map((m) => m.name), ['Baursak']);
    });

    test('a chip leaves the search and browses the category', () async {
      final model = MealsModel(FakeMealsRepository());
      await model.search('plov');

      await model.setCategory('Breakfast');

      expect(model.query, isEmpty);
      expect(model.searching, isFalse);
      expect(model.items, hasLength(2));
    });
  });
}
