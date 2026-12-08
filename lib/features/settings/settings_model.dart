import 'package:flutter/foundation.dart';

import '../../core/storage/key_value_store.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._store, {
    this._dark = false,
    this._defaultCategory,
    this._onboarded = false,
  });

  static const darkKey = 'darkMode';
  static const categoryKey = 'defaultCategory';
  static const onboardedKey = 'onboarded';

  static Future<SettingsModel> load(KeyValueStore store) async => SettingsModel(
    store,
    dark: await store.getBool(darkKey) ?? false,
    defaultCategory: await store.getString(categoryKey),
    onboarded: await store.getBool(onboardedKey) ?? false,
  );

  final KeyValueStore _store;
  bool _dark;
  String? _defaultCategory;
  bool _onboarded;

  bool get dark => _dark;
  String? get defaultCategory => _defaultCategory;
  bool get onboarded => _onboarded;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _store.setBool(darkKey, value);
  }

  Future<void> setDefaultCategory(String? category) async {
    _defaultCategory = category;
    notifyListeners();
    if (category == null) {
      await _store.remove(categoryKey);
    } else {
      await _store.setString(categoryKey, category);
    }
  }

  Future<void> finishOnboarding() async {
    _onboarded = true;
    notifyListeners();
    await _store.setBool(onboardedKey, true);
  }
}
