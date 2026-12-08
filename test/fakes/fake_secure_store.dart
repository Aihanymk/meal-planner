import 'package:meal_planner/core/storage/secure_store.dart';

class FakeSecureStore implements SecureStore {
  FakeSecureStore([this._token]);

  String? _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async => _token = null;
}
