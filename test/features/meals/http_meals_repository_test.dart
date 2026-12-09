import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meals/http_meals_repository.dart';
import 'package:meal_planner/features/meals/meal.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/memory_meals_cache.dart';
import '../../fixtures/meal_json.dart';

HttpMealsRepository repoWith(
  MockClientHandler handler, [
  MemoryMealsCache? cache,
]) => HttpMealsRepository(
  ApiClient(
    MockClient(handler),
    host: 'www.themealdb.com',
    store: FakeSecureStore(),
    sendToken: false,
  ),
  cache ?? MemoryMealsCache(),
);

http.Response jsonResponse(String body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(body), status);

void main() {
  group('HttpMealsRepository', () {
    test('a category goes to filter.php and is saved to the cache', () async {
      Uri? asked;
      final cache = MemoryMealsCache();
      final repo = repoWith((request) async {
        asked = request.url;
        return jsonResponse(mealsBody([plovJson()]));
      }, cache);

      final result = await repo.browse(category: 'Chicken');

      expect(asked?.path, '/api/json/v1/1/filter.php');
      expect(asked?.queryParameters['c'], 'Chicken');
      expect(result.items.single.name, 'Chicken plov');
      expect(cache.byCategory['Chicken'], hasLength(1));
    });

    test('a query goes to search.php?s=', () async {
      Uri? asked;
      final repo = repoWith((request) async {
        asked = request.url;
        return jsonResponse(mealsBody([plovJson()]));
      });

      await repo.browse(query: ' plov ', category: 'Beef');

      expect(asked?.path, '/api/json/v1/1/search.php');
      expect(asked?.queryParameters['s'], 'plov');
    });

    test('"meals": null (no match) is an empty list, not an error', () async {
      final repo = repoWith((_) async => jsonResponse(mealsBody(null)));

      final result = await repo.browse(query: 'zzzz', category: 'Beef');

      expect(result.items, isEmpty);
    });

    test('"meals": "no data found" (a string) is an empty list too', () async {
      final repo = repoWith(
        (_) async => jsonResponse(jsonEncode({'meals': 'no data found'})),
      );

      final result = await repo.browse(query: 'x', category: 'Beef');

      expect(result.items, isEmpty);
    });

    test('offline with a saved category → the saved list, flagged', () async {
      final cache = MemoryMealsCache()
        ..byCategory['Chicken'] = [const MealSummary(id: '1', name: 'Plov')]
        ..saved['Chicken'] = DateTime(2026, 12, 9, 10);
      final repo = repoWith(
        (_) async => throw const SocketException('down'),
        cache,
      );

      final result = await repo.browse(category: 'Chicken');

      expect(result.fromCache, isTrue);
      expect(result.savedAt, DateTime(2026, 12, 9, 10));
      expect(result.items.single.name, 'Plov');
    });

    test('offline with nothing saved → NoConnectionException', () async {
      final repo = repoWith((_) async => throw const SocketException('down'));

      await expectLater(
        repo.browse(category: 'Chicken'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test(
      'a broken field → BadResponseException naming resource and field',
      () async {
        final broken = plovJson()..['strMeal'] = 42;
        final repo = repoWith((_) async => jsonResponse(mealsBody([broken])));

        await expectLater(
          repo.meal('52771'),
          throwsA(
            isA<BadResponseException>().having(
              (e) => e.detail,
              'detail',
              allOf(contains('meals'), contains('strMeal')),
            ),
          ),
        );
      },
    );

    test('lookup of an unknown id → NotFoundException', () async {
      final repo = repoWith((_) async => jsonResponse(mealsBody(null)));

      await expectLater(repo.meal('1'), throwsA(isA<NotFoundException>()));
    });
  });
}
