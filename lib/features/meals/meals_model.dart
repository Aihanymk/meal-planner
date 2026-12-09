import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'meal.dart';
import 'meals_repository.dart';

class MealsModel extends ChangeNotifier {
  MealsModel(this._repo, {String? category})
    : _category = category ?? fallbackCategory;

  static const fallbackCategory = 'Chicken';

  final MealsRepository _repo;

  List<String> _categories = const [];
  List<MealSummary> _items = const [];
  ApiException? _error;
  bool _loading = false;
  bool _fromCache = false;
  DateTime? _savedAt;
  bool _started = false;
  String _query = '';
  String _category;

  int _generation = 0;
  bool _disposed = false;

  List<String> get categories => _categories;
  List<MealSummary> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  bool get fromCache => _fromCache;
  DateTime? get savedAt => _savedAt;
  bool get started => _started;
  String get query => _query;
  String get category => _category;

  bool get searching => _query.isNotEmpty;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    await loadCategories();
    await load();
  }

  Future<void> loadCategories() async {
    try {
      final names = await _repo.categories();
      if (_disposed) return;
      _categories = names;
      if (names.isNotEmpty && !names.contains(_category)) {
        _category = names.first;
      }
      _notify();
    } on ApiException {
      return;
    }
  }

  Future<void> search(String query) {
    _query = query.trim();
    return load();
  }

  Future<void> setCategory(String category) {
    _category = category;
    _query = '';
    return load();
  }

  Future<void> retry() async {
    await Future.wait([if (_categories.isEmpty) loadCategories(), load()]);
  }

  Future<void> load() async {
    final generation = ++_generation;
    _loading = true;
    _error = null;
    _notify();
    try {
      final result = await _repo.browse(query: _query, category: _category);
      if (generation != _generation) return;
      _items = result.items;
      _fromCache = result.fromCache;
      _savedAt = result.savedAt;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _error = e;
      _fromCache = false;
    } finally {
      if (generation == _generation) {
        _loading = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
