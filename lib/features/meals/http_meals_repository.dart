import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field_exception.dart';
import '../../core/api/json_fields.dart';
import 'meal.dart';
import 'meals_cache.dart';
import 'meals_repository.dart';

class HttpMealsRepository implements MealsRepository {
  HttpMealsRepository(
    this._api,
    this._cache, {
    this.basePath = '/api/json/v1/1',
  });

  final ApiClient _api;
  final MealsCache _cache;
  final String basePath;

  @override
  Future<List<String>> categories() async {
    try {
      final response = await _api.get('$basePath/categories.php');
      final names = _parse(() {
        final body = _api.decode(response) as Map<String, dynamic>;
        return [
          for (final e in body.list('categories'))
            (e as Map<String, dynamic>).field<String>('strCategory'),
        ];
      });
      await _cache.saveCategories(names);
      return names;
    } on NoConnectionException {
      final saved = await _cache.loadCategories();
      if (saved == null) rethrow;
      return saved;
    }
  }

  @override
  Future<MealsResult> browse({
    String query = '',
    required String category,
  }) async {
    final q = query.trim();
    try {
      final response = q.isEmpty
          ? await _api.get('$basePath/filter.php', query: {'c': category})
          : await _api.get('$basePath/search.php', query: {'s': q});
      final items = _parse(
        () => [
          for (final row in _rows(_api.decode(response)))
            MealSummary.fromJson(row),
        ],
      );
      if (q.isEmpty) await _cache.saveCategory(category, items);
      return (items: items, fromCache: false, savedAt: null);
    } on NoConnectionException {
      if (q.isEmpty) {
        final saved = await _cache.loadCategory(category);
        if (saved == null) rethrow;
        return (
          items: saved,
          fromCache: true,
          savedAt: await _cache.savedAt(category),
        );
      }
      final all = await _cache.loadAll();
      if (all.isEmpty) rethrow;
      final lower = q.toLowerCase();
      return (
        items: [
          for (final m in all)
            if (m.name.toLowerCase().contains(lower)) m,
        ],
        fromCache: true,
        savedAt: null,
      );
    }
  }

  @override
  Future<Meal> meal(String id) async {
    final response = await _api.get('$basePath/lookup.php', query: {'i': id});
    final rows = _parse(() => _rows(_api.decode(response)));
    if (rows.isEmpty) throw const NotFoundException();
    return _parse(() => Meal.fromJson(rows.first));
  }

  List<Map<String, dynamic>> _rows(Object? body) {
    final value = (body as Map<String, dynamic>)['meals'];
    if (value == null || value is String) return const [];
    if (value is! List) {
      throw JsonFieldException('meals', 'List or null', value);
    }
    return [for (final e in value) e as Map<String, dynamic>];
  }

  T _parse<T>(T Function() build) {
    try {
      return build();
    } on JsonFieldException catch (e, st) {
      log('meals: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('meals.$e');
    } on TypeError catch (e, st) {
      log('meals: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('meals: $e');
    }
  }
}
