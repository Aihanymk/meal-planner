import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    required this._store,
    this.defaultQuery = const {},
    this.sendToken = true,
    this.timeout = const Duration(seconds: 10),
  });

  static http.Client defaultHttpClient() => IOClient(
    HttpClient()..connectionTimeout = const Duration(seconds: 10),
  );

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final Map<String, String> defaultQuery;
  final bool sendToken;
  final Duration timeout;

  Future<http.Response> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<http.Response> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);

  Future<http.Response> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);

  Future<http.Response> delete(String path) => _send('DELETE', path);

  dynamic decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final params = {...defaultQuery, ...?query};
    final uri = Uri.https(host, path, params.isEmpty ? null : params);
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(hasBody: body != null));
    if (body != null) request.body = jsonEncode(body);

    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }

    if (kDebugMode) {
      log(
        '$method $path -> ${response.statusCode} (${watch.elapsedMilliseconds} ms)',
        name: 'api',
      );
    }
    _check(response);
    return response;
  }

  Future<Map<String, String>> _headers({required bool hasBody}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (hasBody) headers['Content-Type'] = 'application/json';
    if (sendToken) {
      final token = await _store.readToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  void _check(http.Response response) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) return;
    throw switch (status) {
      401 || 403 => const UnauthorizedException(),
      404 => const NotFoundException(),
      >= 400 && < 500 => ClientErrorException(status),
      >= 500 => ServerException(status),
      _ => BadResponseException('unexpected HTTP $status'),
    };
  }
}
