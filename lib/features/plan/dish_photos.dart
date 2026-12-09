import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/storage/key_value_store.dart';

abstract interface class DishPhotos {
  Future<String?> pathFor(String planId);

  Future<String> save(String planId, String sourcePath);

  Future<void> remove(String planId);
}

class FileDishPhotos implements DishPhotos {
  FileDishPhotos(this._store);

  final KeyValueStore _store;

  static String _key(String planId) => 'dishPhoto_$planId';

  @override
  Future<String?> pathFor(String planId) async {
    final path = await _store.getString(_key(planId));
    if (path == null) return null;
    if (!await File(path).exists()) {
      await _store.remove(_key(planId));
      return null;
    }
    return path;
  }

  @override
  Future<String> save(String planId, String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final target = '${dir.path}/dish_${planId}_$stamp.jpg';
    await File(sourcePath).copy(target);
    await _deleteFile(await _store.getString(_key(planId)));
    await _store.setString(_key(planId), target);
    return target;
  }

  @override
  Future<void> remove(String planId) async {
    await _deleteFile(await _store.getString(_key(planId)));
    await _store.remove(_key(planId));
  }

  Future<void> _deleteFile(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
