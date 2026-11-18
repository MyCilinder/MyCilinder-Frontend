import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mycilinder_frontend/services/api_client.dart';
import 'package:mycilinder_frontend/services/cognito_auth.dart';
import 'package:mycilinder_frontend/services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// perfil falso
Map<String, dynamic> profileJson(String name) => {
      'id': '8d0c5e2a-3b4f-4a8e-9c1d-2f6b7a8e9d01',
      'email': 'alexis@example.com',
      'displayName': name,
      'createdAt': '2026-11-17T18:00:00Z',
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // almacenamiento falso
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  // lee el perfil
  test('lee el perfil', () async {
    final api = ApiClient(
      httpClient: MockClient((request) async {
        return http.Response(jsonEncode(profileJson('Alexis')), 200);
      }),
    );
    final auth = CognitoAuth(api: api);
    final profiles = ProfileService(api: api, auth: auth);

    final profile = await profiles.get();

    expect(profile.displayName, 'Alexis');
    expect(profile.email, 'alexis@example.com');
    expect(profile.createdAt.year, 2026);
    expect(auth.displayName, 'Alexis');
  });

  // cambia el nombre
  test('cambia el nombre', () async {
    late http.Request sent;
    final api = ApiClient(
      httpClient: MockClient((request) async {
        sent = request;
        final name = jsonDecode(request.body)['displayName'] as String;
        return http.Response(jsonEncode(profileJson(name)), 200);
      }),
    );
    final auth = CognitoAuth(api: api);
    final profiles = ProfileService(api: api, auth: auth);

    final profile = await profiles.updateDisplayName('Alexis Flores');

    expect(sent.method, 'PATCH');
    expect(sent.url.path, '/api/v1/me');
    expect(profile.displayName, 'Alexis Flores');
    expect(auth.displayName, 'Alexis Flores');
  });
}
