abstract interface class AuthRepository {
  Future<String> login(String username, String password);
}
