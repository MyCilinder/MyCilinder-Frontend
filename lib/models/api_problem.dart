class ApiProblem implements Exception {
  final String type;
  final String title;
  final int status;
  final String? detail;
  final String? instance;
  final String correlationId;
  final List<String>? errors;

  const ApiProblem({
    required this.type,
    required this.title,
    required this.status,
    required this.correlationId,
    this.detail,
    this.instance,
    this.errors,
  });

  factory ApiProblem.fromJson(
    Map<String, dynamic> json, {
    String? headerCorrelationId,
  }) {
    List<String>? parsedErrors;
    if (json['errors'] is List) {
      parsedErrors = (json['errors'] as List)
          .map((e) {
            if (e is Map<String, dynamic>) {
              final field = e['field'] as String?;
              final rule = e['rule'] as String? ?? '';
              return field != null ? '$field: $rule' : rule;
            }
            return e.toString();
          })
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return ApiProblem(
      type: json['type'] as String? ?? '/problems/unavailable',
      title: json['title'] as String? ?? 'Error',
      status: (json['status'] as num?)?.toInt() ?? 500,
      detail: json['detail'] as String?,
      instance: json['instance'] as String?,
      correlationId: (json['correlationId'] as String?) ??
          headerCorrelationId ??
          'unknown',
      errors: parsedErrors,
    );
  }

  bool get isNotFound => status == 404 || type == '/problems/not-found';
  bool get isConflict => status == 409 || type == '/problems/conflict';
  bool get isRateLimited => status == 429 || type == '/problems/rate-limited';
  bool get isQuotaExceeded => type == '/problems/quota-exceeded';
  bool get isLimitExceeded => status == 422 || type == '/problems/limit-exceeded';
  bool get isUnauthorized => status == 401 || type == '/problems/unauthenticated';
  bool get isForbidden => status == 403 || type == '/problems/forbidden';

  @override
  String toString() {
    return 'ApiProblem(status: $status, type: $type, title: $title, correlationId: $correlationId, detail: $detail)';
  }
}

