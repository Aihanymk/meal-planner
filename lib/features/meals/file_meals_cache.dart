import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/json_field_exception.dart';
import 'meal.dart';
import 'meals_cache.dart';

class FileMealsCache implements MealsCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/meals_cache.json');
  }

  Future<Map<String, dynamic>> _read() async {
    final file = await _file();
    if (!await file.exists()) return {};
    try {
      return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } on FormatException {
      return {};
    } on TypeError {
      return {};
    }
  }

  Future<void> _write(Map<String, dynamic> data) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(data));
  }

  @override
  Future<void> saveCategories(List<String> categories) async {
    final data = await _read();
    data['categories'] = categories;
    await _write(data);
  }

  @override
  Future<List<String>?> loadCategories() async {
    final list = (await _read())['categories'];
    if (list is! List) return null;
    return [
      for (final e in list)
        if (e is String) e,
    ];
  }

  @override
  Future<void> saveCategory(String category, List<MealSummary> meals) async {
    final data = await _read();
    final byCategory = data['byCategory'] is Map<String, dynamic>
        ? data['byCategory'] as Map<String, dynamic>
        : <String, dynamic>{};
    byCategory[category] = [for (final m in meals) m.toJson()];
    data['byCategory'] = byCategory;
    final savedAt = data['savedAt'] is Map<String, dynamic>
        ? data['savedAt'] as Map<String, dynamic>
        : <String, dynamic>{};
    savedAt[category] = DateTime.now().toIso8601String();
    data['savedAt'] = savedAt;
    await _write(data);
  }

  @override
  Future<List<MealSummary>?> loadCategory(String category) async {
    final byCategory = (await _read())['byCategory'];
    if (byCategory is! Map<String, dynamic>) return null;
    final list = byCategory[category];
    if (list is! List) return null;
    return _parse(list);
  }

  @override
  Future<DateTime?> savedAt(String category) async {
    final savedAt = (await _read())['savedAt'];
    if (savedAt is! Map<String, dynamic>) return null;
    final value = savedAt[category];
    return value is String ? DateTime.tryParse(value) : null;
  }

  @override
  Future<List<MealSummary>> loadAll() async {
    final byCategory = (await _read())['byCategory'];
    if (byCategory is! Map<String, dynamic>) return const [];
    final seen = <String>{};
    return [
      for (final list in byCategory.values)
        if (list is List)
          for (final m in _parse(list) ?? const <MealSummary>[])
            if (seen.add(m.id)) m,
    ];
  }

  List<MealSummary>? _parse(List<dynamic> list) {
    try {
      return [
        for (final e in list) MealSummary.fromJson(e as Map<String, dynamic>),
      ];
    } on JsonFieldException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
