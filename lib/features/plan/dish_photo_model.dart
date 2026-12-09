import 'dart:async';

import 'package:flutter/foundation.dart';

import 'dish_photos.dart';
import 'plan_entry.dart';
import 'plan_model.dart';

class DishPhotoModel extends ChangeNotifier {
  DishPhotoModel(this._plan, this._photos) {
    _plan.addListener(_planChanged);
  }

  final PlanModel _plan;
  final DishPhotos _photos;

  Map<String, String> _paths = const {};
  List<PlanEntry>? _seen;
  bool _disposed = false;

  String? pathFor(String? planId) => planId == null ? null : _paths[planId];

  void _planChanged() {
    if (identical(_plan.items, _seen)) return;
    unawaited(load());
  }

  Future<void> load() async {
    final entries = _plan.items;
    _seen = entries;
    final paths = <String, String>{};
    for (final entry in entries) {
      final id = entry.id;
      if (id == null) continue;
      final path = await _photos.pathFor(id);
      if (path != null) paths[id] = path;
    }
    if (!identical(entries, _seen)) return;
    _paths = paths;
    _notify();
  }

  Future<void> setPhoto(String planId, String sourcePath) async {
    final path = await _photos.save(planId, sourcePath);
    _paths = {..._paths, planId: path};
    _notify();
  }

  Future<void> remove(String planId) async {
    await _photos.remove(planId);
    _paths = {..._paths}..remove(planId);
    _notify();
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
