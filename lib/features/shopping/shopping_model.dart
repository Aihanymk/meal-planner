import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/key_value_store.dart';
import '../meals/meal.dart';
import '../meals/meals_repository.dart';
import '../plan/plan_entry.dart';
import '../plan/plan_model.dart';
import 'shopping_item.dart';
import 'shopping_list.dart';

class ShoppingModel extends ChangeNotifier {
  ShoppingModel(this._plan, this._meals, this._store) {
    _plan.addListener(_planChanged);
  }

  static const ticksKey = 'shoppingTicks';

  final PlanModel _plan;
  final MealsRepository _meals;
  final KeyValueStore _store;

  final Map<String, Meal> _recipes = {};
  List<PlanEntry>? _builtFrom;
  List<ShoppingItem> _items = const [];
  Set<String> _ticked = {};
  int _missing = 0;
  ApiException? _error;
  bool _loading = false;
  int _generation = 0;
  bool _disposed = false;

  List<ShoppingItem> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  int get missing => _missing;
  bool isTicked(ShoppingItem item) => _ticked.contains(item.key);
  int get left => _items.where((i) => !isTicked(i)).length;

  void _planChanged() {
    if (identical(_plan.items, _builtFrom)) return;
    unawaited(load());
  }

  Future<void> load() async {
    final generation = ++_generation;
    final entries = _plan.items;
    _builtFrom = entries;
    _loading = true;
    _error = null;
    _notify();
    try {
      _ticked = (await _store.getStringList(ticksKey) ?? const []).toSet();
      final needed = {
        for (final e in entries)
          if (!e.cooked && !_recipes.containsKey(e.mealId)) e.mealId,
      };
      for (final id in needed) {
        try {
          _recipes[id] = await _meals.meal(id);
        } on NotFoundException {
          continue;
        }
      }
      if (generation != _generation) return;
      final result = buildShoppingList(entries, _recipes);
      _items = result.items;
      _missing = result.missing;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _error = e;
    } finally {
      if (generation == _generation) {
        _loading = false;
        _notify();
      }
    }
  }

  Future<void> toggle(ShoppingItem item) async {
    final key = item.key;
    _ticked = _ticked.contains(key)
        ? ({..._ticked}..remove(key))
        : {..._ticked, key};
    _notify();
    await _store.setStringList(ticksKey, _ticked.toList());
  }

  Future<void> clearTicks() async {
    _ticked = {};
    _notify();
    await _store.remove(ticksKey);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _plan.removeListener(_planChanged);
    super.dispose();
  }
}
