import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mycilinder_frontend/services/api_client.dart';
import 'package:mycilinder_frontend/services/api_exception.dart';
import 'package:mycilinder_frontend/services/cognito_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// id token falso
String fakeIdToken() {
  String part(Map<String, dynamic> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.'
      '${part({'name': 'Alexis', 'email': 'alexis@example.com'})}.firma';
}

// respuesta de tokens
http.Response tokens(String access, {bool refresh = true}) {
  return http.Response(
    jsonEncode({
      'accessToken': access,
      'idToken': fakeIdToken(),
      if (refresh) 'refreshToken': 'r1',
      'expiresIn': 3600,
      'tokenType': 'Bearer',
    }),
    200,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // almacenamiento falso
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  // login guarda la sesion
  test('login guarda la sesion', () async {
    final api = ApiClient(
      httpClient: MockClient((request) async => tokens('a1')),
    );
    final auth = CognitoAuth(api: api);
    await auth.load();

    await auth.login(email: 'alexis@example.com', password: 'x');

    expect(auth.isLoggedIn, isTrue);
    expect(auth.displayName, 'Alexis');
    expect(auth.email, 'alexis@example.com');
    expect(await auth.accessToken(), 'a1');

    // sesion recordada
    final again = CognitoAuth(api: api);
    await again.load();
    expect(again.isLoggedIn, isTrue);
  });

  // cuenta sin confirmar
  test('cuenta sin confirmar', () async {
    final api = ApiClient(
      httpClient: MockClient((request) async => http.Response(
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
          )),
    );
    final auth = CognitoAuth(api: api);
    await auth.load();

    expect(
      () => auth.login(email: 'a@b.com', password: 'x'),
      throwsA(isA<ApiException>()
          .having((e) => e.hasRule('account-not-confirmed'), 'regla', true)),
    );
  });

  // renueva con 401
  test('renueva con 401', () async {
    var meCalls = 0;
    final api = ApiClient(
      httpClient: MockClient((request) async {
        switch (request.url.path) {
          case '/api/v1/auth/login':
            return tokens('viejo');
          case '/api/v1/auth/refresh':
            return tokens('nuevo', refresh: false);
          default:
            meCalls++;
            final ok = request.headers['Authorization'] == 'Bearer nuevo';
            return ok ? http.Response('{"id":"1"}', 200) : http.Response('', 401);
        }
      }),
    );
    final auth = CognitoAuth(api: api);
    await auth.load();
    await auth.login(email: 'a@b.com', password: 'x');

    final me = await api.get('/me');

    expect(me, {'id': '1'});
    expect(meCalls, 2);
    expect(await auth.accessToken(), 'nugit commit -m "feat: feed search, auth models from the openapi contract and remove old login screen"evo');
  });

  // refresh vencido cierra sesion
  test('refresh vencido cierra sesion', () async {
    final api = ApiClient(
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/login') return tokens('a1');
        return http.Response('', 401);
      }),
    );
    final auth = CognitoAuth(api: api);
    await auth.load();
    await auth.login(email: 'a@b.com', password: 'x');

    expect(await auth.refresh(), isFalse);
    expect(auth.isLoggedIn, isFalse);
  });

  // logout borra la sesion
  test('logout borra la sesion', () async {
    String? revoked;
    final api = ApiClient(
      httpClient: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/logout') {
          revoked = jsonDecode(request.body)['refreshToken'] as String;
          return http.Response('', 204);
        }
        return tokens('a1');
      }),
    );
    final auth = CognitoAuth(api: api);
    await auth.load();
    await auth.login(email: 'a@b.com', password: 'x');

    await auth.logout();

    expect(revoked, 'r1');
    expect(auth.isLoggedIn, isFalse);
    expect(await auth.accessToken(), isNull);
  });
}
