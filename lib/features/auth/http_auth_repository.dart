import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field_exception.dart';
import '../../core/api/json_fields.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<String> login(String username, String password) async {
    try {
      final response = await _api.post('/auth/login', {
        'username': username,
        'password': password,
      });
      final body = _api.decode(response) as Map<String, dynamic>;
      return body.field<String>('accessToken');
    } on ClientErrorException catch (e) {
      if (e.status == 400) throw const UnauthorizedException();
      rethrow;
    } on JsonFieldException catch (e) {
      throw BadResponseException('auth.$e');
    } on TypeError catch (e) {
      throw BadResponseException('auth: $e');
    }
  }
}
