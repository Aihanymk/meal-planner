import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';

import '../../fakes/fake_secure_store.dart';

ApiClient clientWith(
  MockClientHandler handler, {
  String? token,
  bool sendToken = true,
  Duration timeout = const Duration(seconds: 10),
}) => ApiClient(
  MockClient(handler),
  host: 'example.com',
  store: FakeSecureStore(token),
  sendToken: sendToken,
  timeout: timeout,
);

void main() {
  group('ApiClient: status → exception', () {
    test('404 → NotFoundException', () async {
      final api = clientWith((_) async => http.Response('{}', 404));

      await expectLater(api.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException with the status', () async {
      final api = clientWith((_) async => http.Response('oops', 500));

      await expectLater(
        api.get('/x'),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('401 → UnauthorizedException', () async {
      final api = clientWith((_) async => http.Response('{}', 401));

      await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    });

    test('SocketException → NoConnectionException', () async {
      final api = clientWith((_) async => throw const SocketException('down'));

      await expectLater(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a server that never answers → NoConnectionException', () async {
      final never = Completer<http.Response>();
      final api = clientWith(
        (_) => never.future,
        timeout: const Duration(milliseconds: 50),
      );

      await expectLater(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });
  });

  group('ApiClient: token', () {
    test('adds Authorization: Bearer from secure storage', () async {
      http.Request? seen;
      final api = clientWith((request) async {
        seen = request;
        return http.Response('{}', 200);
      }, token: 'abc');

      await api.get('/x');

      expect(seen?.headers['Authorization'], 'Bearer abc');
    });

    test('sends no token when sendToken is false', () async {
      http.Request? seen;
      final api = clientWith(
        (request) async {
          seen = request;
          return http.Response('{}', 200);
        },
        token: 'abc',
        sendToken: false,
      );

      await api.get('/x');

      expect(seen?.headers.containsKey('Authorization'), isFalse);
    });
  });
}
