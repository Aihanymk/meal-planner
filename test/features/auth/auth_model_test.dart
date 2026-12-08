import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/auth/auth_model.dart';
import 'package:meal_planner/features/auth/fake_auth_repository.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  group('AuthModel', () {
    test('login saves the token in secure storage', () async {
      final store = FakeSecureStore();
      final auth = AuthModel(FakeAuthRepository(delay: Duration.zero), store);

      await auth.login(' aihanym ', 'password');

      expect(auth.signedIn, isTrue);
      expect(await store.readToken(), 'fake-token-aihanym');
    });

    test('a wrong password throws and stays signed out', () async {
      final auth = AuthModel(
        FakeAuthRepository(delay: Duration.zero),
        FakeSecureStore(),
      );

      await expectLater(
        auth.login('a', 'wrong'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(auth.signedIn, isFalse);
    });

    test('expire (a 401) clears the token and says why', () async {
      final store = FakeSecureStore('old');
      final auth = AuthModel(FakeAuthRepository(), store, token: 'old');

      await auth.expire();

      expect(auth.signedIn, isFalse);
      expect(auth.expired, isTrue);
      expect(await store.readToken(), isNull);
    });
  });
}
