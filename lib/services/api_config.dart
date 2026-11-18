import 'package:flutter/foundation.dart';

// config del backend
class ApiConfig {
  // url con dart define
  static const String _fromEnv = String.fromEnvironment('API_BASE_URL');

  // url segun plataforma
  static String get baseUrl {
    if (_fromEnv.isNotEmpty) return _fromEnv;

    // emulador android
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }

    // web y escritorio
    return 'http://127.0.0.1:8000/api/v1';
  }

  // tiempo maximo
  static const Duration timeout = Duration(seconds: 15);

  // feed falso mientras no exista catalog
  static const bool fakeCatalog =
      bool.fromEnvironment('FAKE_CATALOG', defaultValue: true);
}
