class CreateReportRequest {
  final String targetType; // 'VIDEO' or 'COMMENT'
  final String targetId;
  final String reason; // 'SPAM', 'HARASSMENT', 'SEXUAL_CONTENT', 'VIOLENCE', 'COPYRIGHT', 'OTHER'
  final String? details;

  const CreateReportRequest({
    required this.targetType,
    required this.targetId,
    required this.reason,
    this.details,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason,
    };
    if (details != null && details!.trim().isNotEmpty) {
      map['details'] = details!.trim();
    }
    return map;
  }
}

class Report {
  final String id;
  final String reporterId;
  final String targetType;
  final String targetId;
  final String reason;
  final String status;
  final DateTime createdAt;

  const Report({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'] as String? ?? '',
      reporterId: json['reporterId'] as String? ?? '',
      targetType: json['targetType'] as String? ?? 'VIDEO',
      targetId: json['targetId'] as String? ?? '',
      reason: json['reason'] as String? ?? 'OTHER',
      status: json['status'] as String? ?? 'OPEN',
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

