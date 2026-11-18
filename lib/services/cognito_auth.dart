import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'api_exception.dart';
import 'token_storage.dart';

// sesion de cognito
class CognitoAuth extends ChangeNotifier {
  CognitoAuth({ApiClient? api, TokenStorage? storage})
      : _api = api ?? ApiClient.instance,
        _storage = storage ?? TokenStorage();

  // una para toda la app
  static final CognitoAuth instance = CognitoAuth();

  final ApiClient _api;
  final TokenStorage _storage;

  StoredTokens? _tokens;
  Future<bool>? _refreshing;
  String? _profileName;

  // hay sesion
  bool get isLoggedIn => _tokens != null;

  // nombre del perfil o del token
  String get displayName => _profileName ?? _claim('name') ?? '';

  // nombre nuevo del perfil
  void setProfileName(String name) {
    if (name == _profileName) return;
    _profileName = name;
    notifyListeners();
  }

  // correo del token
  String get email => _claim('email') ?? '';

  // cargar al abrir la app
  Future<void> load() async {
    try {
      _tokens = await _storage.read();
    } catch (_) {
      _tokens = null;
    }

    // conectar al cliente
    _api.tokenGetter = accessToken;
    _api.onUnauthorized = refresh;
    notifyListeners();
  }

  // registro
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await _api.post('/auth/register', auth: false, body: {
      'email': email,
      'password': password,
      'displayName': displayName,
    });
  }

  // confirmar codigo
  Future<void> confirm({required String email, required String code}) async {
    await _api.post('/auth/confirm', auth: false, body: {
      'email': email,
      'code': code,
    });
  }

  // reenviar codigo
  Future<void> resendCode(String email) async {
    await _api.post('/auth/resend-code', auth: false, body: {'email': email});
  }

  // login
  Future<void> login({required String email, required String password}) async {
    final json = await _api.post('/auth/login', auth: false, body: {
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;

    _tokens = StoredTokens(
      accessToken: json['accessToken'] as String,
      idToken: json['idToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresAt: _expiresAt(json['expiresIn']),
    );
    _profileName = null;
    await _storage.write(_tokens!);
    notifyListeners();
  }

  // token vigente
  Future<String?> accessToken() async {
    final tokens = _tokens;
    if (tokens == null) return null;
    if (tokens.isExpired && !await refresh()) return null;
    return _tokens?.accessToken;
  }

  // renovar token
  Future<bool> refresh() {
    // una sola a la vez
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _doRefresh() async {
    final tokens = _tokens;
    if (tokens == null) return false;

    try {
      final json = await _api.post('/auth/refresh', auth: false, body: {
        'refreshToken': tokens.refreshToken,
      }) as Map<String, dynamic>;

      _tokens = StoredTokens(
        accessToken: json['accessToken'] as String,
        idToken: json['idToken'] as String,
        refreshToken: tokens.refreshToken,
        expiresAt: _expiresAt(json['expiresIn']),
      );
      await _storage.write(_tokens!);
      return true;
    } on ApiException catch (e) {
      // refresh invalido
      if (e.status == 401 || e.status == 400) await _clearSession();
      return false;
    }
  }

  // cerrar sesion
  Future<void> logout() async {
    final tokens = _tokens;
    if (tokens == null) return;

    try {
      await _api.post('/auth/logout', body: {
        'refreshToken': tokens.refreshToken,
      });
    } catch (_) {
      // se cierra igual
    }
    await _clearSession();
  }

  // borrar sesion
  Future<void> _clearSession() async {
    _tokens = null;
    _profileName = null;
    await _storage.clear();
    notifyListeners();
  }

  // vence un minuto antes
  DateTime _expiresAt(Object? expiresIn) {
    final seconds = expiresIn is int ? expiresIn : 3600;
    return DateTime.now().add(Duration(seconds: seconds - 60));
  }

  // leer dato del id token
  String? _claim(String name) {
    final token = _tokens?.idToken;
    if (token == null) return null;
    try {
      final payload = token.split('.')[1];
      final json = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(payload))),
      );
      final value = json[name];
      return value is String ? value : null;
    } catch (_) {
      return null;
    }
  }
}
