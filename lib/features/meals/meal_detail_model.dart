import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'meal.dart';
import 'meals_repository.dart';

class MealDetailModel extends ChangeNotifier {
  MealDetailModel(this._repo, this.summary);

  final MealsRepository _repo;

  final MealSummary summary;

  Meal? _meal;
  bool _loading = false;
  ApiException? _error;
  bool _disposed = false;

  Meal? get meal => _meal;
  bool get loading => _loading;
  ApiException? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final meal = await _repo.meal(summary.id);
      if (_disposed) return;
      _meal = meal;
    } on ApiException catch (e) {
      if (_disposed) return;
      _error = e;
    } finally {
      _loading = false;
      _notify();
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
