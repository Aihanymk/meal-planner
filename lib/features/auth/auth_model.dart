import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store, {this._token});

  final AuthRepository _repo;
  final SecureStore _store;
  String? _token;
  bool _expired = false;

  bool get signedIn => _token != null;

  bool get expired => _expired;

  Future<void> login(String username, String password) async {
    final token = await _repo.login(username.trim(), password);
    await _store.saveToken(token);
    _token = token;
    _expired = false;
    notifyListeners();
  }

  Future<void> signOut() => _end(expired: false);

  Future<void> expire() => _end(expired: true);

  Future<void> _end({required bool expired}) async {
    if (_token == null) return;
    _token = null;
    _expired = expired;
    notifyListeners();
    await _store.clear();
  }
}
