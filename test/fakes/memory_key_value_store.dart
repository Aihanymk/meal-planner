import 'package:meal_planner/core/storage/key_value_store.dart';

class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, Object> values = {};

  @override
  Future<bool?> getBool(String key) async => values[key] as bool?;

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<List<String>?> getStringList(String key) async =>
      values[key] as List<String>?;

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}
