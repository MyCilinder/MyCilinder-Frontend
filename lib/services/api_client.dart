import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';
import 'ids.dart';

// dame el token
typedef TokenGetter = Future<String?> Function();

// renueva el token
typedef RefreshCallback = Future<bool> Function();

// cliente del backend
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  // uno para toda la app
  static final ApiClient instance = ApiClient();

  final http.Client _http;

  // lo conecta el login
  TokenGetter? tokenGetter;
  RefreshCallback? onUnauthorized;

  // metodos
  Future<dynamic> get(String path,
          {Map<String, String>? query, bool auth = true}) =>
      _send('GET', path, query: query, auth: auth);

  Future<dynamic> post(String path, {Object? body, bool auth = true}) =>
      _send('POST', path, body: body, auth: auth);

  Future<dynamic> put(String path, {Object? body, bool auth = true}) =>
      _send('PUT', path, body: body, auth: auth);

  Future<dynamic> patch(String path, {Object? body, bool auth = true}) =>
      _send('PATCH', path, body: body, auth: auth);

  Future<dynamic> delete(String path, {bool auth = true}) =>
      _send('DELETE', path, auth: auth);

  // armar y mandar
  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
    bool retried = false,
  }) async {
    // url
    final uri = Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: query);

    // headers
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(auth));
    if (body != null) request.body = jsonEncode(body);

    // mandar
    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(ApiConfig.timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException.timeout();
    } catch (_) {
      throw ApiException.network();
    }

    // token vencido
    if (response.statusCode == 401 &&
        auth &&
        !retried &&
        onUnauthorized != null) {
      if (await onUnauthorized!()) {
        return _send(method, path,
            query: query, body: body, auth: auth, retried: true);
      }
    }

    // todo bien
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }

    // error
    throw ApiException.fromResponse(response);
  }

  // headers comunes
  Future<Map<String, String>> _headers(bool auth) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'X-Correlation-Id': newUuid(),
      'X-Session-Id': await SessionId.get(),
    };

    // token
    if (auth && tokenGetter != null) {
      final token = await tokenGetter!();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }
}
