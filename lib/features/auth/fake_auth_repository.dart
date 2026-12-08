import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  @override
  Future<String> login(String username, String password) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (password != 'password') throw const UnauthorizedException();
    return 'fake-token-$username';
  }
}
