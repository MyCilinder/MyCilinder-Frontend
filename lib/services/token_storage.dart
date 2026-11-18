import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// tokens de cognito
class StoredTokens {
  const StoredTokens({
    required this.accessToken,
    required this.idToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String accessToken;
  final String idToken;
  final String refreshToken;
  final DateTime expiresAt;

  // ya vencio
  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

// guardar tokens seguro
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _access = 'cognito_access_token';
  static const _id = 'cognito_id_token';
  static const _refresh = 'cognito_refresh_token';
  static const _expires = 'cognito_expires_at';

  // leer
  Future<StoredTokens?> read() async {
    final values = await _storage.readAll();
    final access = values[_access];
    final id = values[_id];
    final refresh = values[_refresh];
    final expires = int.tryParse(values[_expires] ?? '');
    if (access == null || id == null || refresh == null || expires == null) {
      return null;
    }
    return StoredTokens(
      accessToken: access,
      idToken: id,
      refreshToken: refresh,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(expires),
    );
  }

  // guardar
  Future<void> write(StoredTokens tokens) async {
    await _storage.write(key: _access, value: tokens.accessToken);
    await _storage.write(key: _id, value: tokens.idToken);
    await _storage.write(key: _refresh, value: tokens.refreshToken);
    await _storage.write(
      key: _expires,
      value: tokens.expiresAt.millisecondsSinceEpoch.toString(),
    );
  }

  // borrar
  Future<void> clear() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _id);
    await _storage.delete(key: _refresh);
    await _storage.delete(key: _expires);
  }
}
