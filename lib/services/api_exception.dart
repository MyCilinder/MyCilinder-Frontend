import 'dart:convert';

import 'package:http/http.dart' as http;

// error de un campo
class FieldError {
  const FieldError({this.field, required this.rule, this.message});

  final String? field;
  final String rule;
  final String? message;

  factory FieldError.fromJson(Map<String, dynamic> json) {
    return FieldError(
      field: json['field'] as String?,
      rule: json['rule'] as String? ?? '',
      message: json['message'] as String?,
    );
  }
}

// error del backend
class ApiException implements Exception {
  const ApiException({
    required this.status,
    required this.type,
    this.title = '',
    this.detail,
    this.correlationId,
    this.errors = const [],
    this.retryAfter,
  });

  final int status;
  final String type;
  final String title;
  final String? detail;
  final String? correlationId;
  final List<FieldError> errors;
  final Duration? retryAfter;

  // sin internet
  factory ApiException.network() {
    return const ApiException(status: 0, type: '/problems/network');
  }

  // tardo mucho
  factory ApiException.timeout() {
    return const ApiException(status: 0, type: '/problems/timeout');
  }

  // leer respuesta
  factory ApiException.fromResponse(http.Response response) {
    // retry after
    final retryHeader = response.headers['retry-after'];
    final retrySeconds = retryHeader == null ? null : int.tryParse(retryHeader);
    final retryAfter =
        retrySeconds == null ? null : Duration(seconds: retrySeconds);

    // problem details
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is Map<String, dynamic>) {
        final rawErrors = json['errors'];
        return ApiException(
          status: json['status'] as int? ?? response.statusCode,
          type: json['type'] as String? ?? '/problems/unknown',
          title: json['title'] as String? ?? '',
          detail: json['detail'] as String?,
          correlationId: json['correlationId'] as String? ??
              response.headers['x-correlation-id'],
          errors: rawErrors is List
              ? rawErrors
                  .whereType<Map<String, dynamic>>()
                  .map(FieldError.fromJson)
                  .toList()
              : const [],
          retryAfter: retryAfter,
        );
      }
    } catch (_) {
      // respuesta sin json
    }

    return ApiException(
      status: response.statusCode,
      type: '/problems/unknown',
      correlationId: response.headers['x-correlation-id'],
      retryAfter: retryAfter,
    );
  }

  // tiene esta regla
  bool hasRule(String rule) => errors.any((e) => e.rule == rule);

  // mensaje para el usuario
  String get message {
    switch (type) {
      case '/problems/network':
        return 'No hay conexión con el servidor.';
      case '/problems/timeout':
        return 'El servidor tardó demasiado en responder.';
      case '/problems/validation-error':
        final first = errors.isNotEmpty ? errors.first.message : null;
        return first ?? detail ?? 'Revisa los datos que escribiste.';
      case '/problems/unauthenticated':
        return 'Tu sesión expiró, vuelve a iniciar sesión.';
      case '/problems/forbidden':
        if (hasRule('account-not-confirmed')) {
          return 'Primero confirma tu cuenta con el código del correo.';
        }
        return 'No tienes permiso para hacer esto.';
      case '/problems/not-found':
        return 'No se encontró lo que buscas.';
      case '/problems/conflict':
        return detail ?? 'No se pudo completar la acción.';
      case '/problems/limit-exceeded':
        final first = errors.isNotEmpty ? errors.first.message : null;
        return first ?? detail ?? 'Se superó un límite permitido.';
      case '/problems/rate-limited':
        return 'Demasiados intentos, espera un momento.';
      case '/problems/quota-exceeded':
        return 'Ya llegaste al límite de subidas de hoy.';
      case '/problems/unavailable':
        return 'El servicio no está disponible, intenta más tarde.';
      default:
        return 'Ocurrió un error inesperado.';
    }
  }

  @override
  String toString() => 'ApiException($status, $type, $correlationId)';
}
