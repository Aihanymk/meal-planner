import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'plan_entry.dart';
import 'plan_repository.dart';

class PlanModel extends ChangeNotifier {
  PlanModel(this._repo, {this._onUnauthorized});

  final PlanRepository _repo;

  final VoidCallback? _onUnauthorized;

  List<PlanEntry> _items = const [];
  ApiException? _error;
  bool _loading = false;
  final Set<String> _busy = {};
  bool _disposed = false;

  List<PlanEntry> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  bool isBusy(String id) => _busy.contains(id);

  int get toCook => _items.where((e) => !e.cooked).length;

  List<(DateTime, List<PlanEntry>)> get days {
    final result = <(DateTime, List<PlanEntry>)>[];
    for (final e in _items) {
      final day = dayOnly(e.date);
      if (result.isNotEmpty && result.last.$1 == day) {
        result.last.$2.add(e);
      } else {
        result.add((day, [e]));
      }
    }
    return result;
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      _items = _sorted(await _repo.getAll());
    } on UnauthorizedException catch (e) {
      _error = e;
      _onUnauthorized?.call();
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<PlanEntry> save(PlanEntry entry) async {
    final isNew = entry.id == null;
    final saved = await _guard(
      () => isNew ? _repo.create(entry) : _repo.update(entry),
    );
    _items = _sorted(
      isNew
          ? [..._items, saved]
          : [for (final e in _items) e.id == saved.id ? saved : e],
    );
    _notify();
    return saved;
  }

  Future<void> toggleCooked(PlanEntry entry) async {
    final id = entry.id;
    if (id == null || _busy.contains(id)) return;
    _busy.add(id);
    _notify();
    try {
      final saved = await _guard(
        () => _repo.update(entry.copyWith(cooked: !entry.cooked)),
      );
      _items = [for (final e in _items) e.id == id ? saved : e];
    } finally {
      _busy.remove(id);
      _notify();
    }
  }

  Future<void> delete(PlanEntry entry) async {
    final id = entry.id;
    if (id == null || _busy.contains(id)) return;
    _busy.add(id);
    _notify();
    try {
      await _guard(() => _repo.delete(id));
      _items = [
        for (final e in _items)
          if (e.id != id) e,
      ];
    } finally {
      _busy.remove(id);
      _notify();
    }
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on UnauthorizedException {
      _onUnauthorized?.call();
      rethrow;
    }
  }

  static List<PlanEntry> _sorted(List<PlanEntry> list) =>
      [...list]..sort(PlanEntry.byTime);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
