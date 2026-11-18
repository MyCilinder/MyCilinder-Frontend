import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mycilinder_frontend/services/api_client.dart';
import 'package:mycilinder_frontend/services/api_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // preferencias falsas
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // manda headers y token
  test('manda headers y token', () async {
    late http.Request sent;
    final client = ApiClient(
      httpClient: MockClient((request) async {
        sent = request;
        return http.Response('{"ok":true}', 200);
      }),
    )..tokenGetter = () async => 'abc';

    final body = await client.get('/me');

    expect(body, {'ok': true});
    expect(sent.headers['Authorization'], 'Bearer abc');
    expect(sent.headers['X-Session-Id'], isNotEmpty);
    expect(sent.headers['X-Correlation-Id'], isNotEmpty);
  });

  // sin token en rutas publicas
  test('sin token en rutas publicas', () async {
    late http.Request sent;
    final client = ApiClient(
      httpClient: MockClient((request) async {
        sent = request;
        return http.Response('', 204);
      }),
    )..tokenGetter = () async => 'abc';

    final body = await client.post('/auth/confirm', body: {}, auth: false);

    expect(body, isNull);
    expect(sent.headers.containsKey('Authorization'), isFalse);
  });

  // lee problem details
  test('lee problem details', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'type': '/problems/forbidden',
            'title': 'Forbidden',
            'status': 403,
            'correlationId': 'c1',
            'errors': [
              {'rule': 'account-not-confirmed'}
            ],
          }),
          403,
          headers: {'content-type': 'application/problem+json'},
        );
      }),
    );

    expect(
      () => client.post('/auth/login', body: {}, auth: false),
      throwsA(isA<ApiException>()
          .having((e) => e.status, 'status', 403)
          .having((e) => e.hasRule('account-not-confirmed'), 'regla', true)
          .having((e) => e.correlationId, 'correlationId', 'c1')),
    );
  });

  // renueva token una vez
  test('renueva token una vez', () async {
    var calls = 0;
    var refreshes = 0;
    final client = ApiClient(
      httpClient: MockClient((request) async {
        calls++;
        return calls == 1
            ? http.Response('', 401)
            : http.Response('{"ok":true}', 200);
      }),
    )
      ..tokenGetter = (() async => 'abc')
      ..onUnauthorized = () async {
        refreshes++;
        return true;
      };

    final body = await client.get('/me');

    expect(body, {'ok': true});
    expect(calls, 2);
    expect(refreshes, 1);
  });

  // sin conexion
  test('sin conexion', () async {
    final client = ApiClient(
      httpClient: MockClient((request) async {
        throw http.ClientException('sin red');
      }),
    );

    expect(
      () => client.get('/feed', auth: false),
      throwsA(isA<ApiException>()
          .having((e) => e.type, 'type', '/problems/network')),
    );
  });
}
