class UserRef {
  final String id;
  final String displayName;

  const UserRef({
    required this.id,
    required this.displayName,
  });

  factory UserRef.fromJson(Map<String, dynamic> json) {
    return UserRef(
      id: json['id'] as String? ?? '',
      displayName: json['displayName'] as String? ?? 'Usuario',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
  };
}

class VideoDetail {
  final String id;
  final String title;
  final String description;
  final UserRef creator;
  final String? thumbnailUrl;
  final int? durationSeconds;
  final List<String> renditions;
  final int viewCount;
  final DateTime? publishedAt;
  final DateTime createdAt;
  final String? status; // Owner only
  final String? failureReason; // Owner only

  const VideoDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.creator,
    required this.thumbnailUrl,
    required this.durationSeconds,
    required this.renditions,
    required this.viewCount,
    required this.publishedAt,
    required this.createdAt,
    this.status,
    this.failureReason,
  });

  factory VideoDetail.fromJson(Map<String, dynamic> json) {
    final renditionsList = (json['renditions'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        <String>[];

    return VideoDetail(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      creator: json['creator'] is Map<String, dynamic>
          ? UserRef.fromJson(json['creator'] as Map<String, dynamic>)
          : const UserRef(id: '', displayName: 'Usuario'),
      thumbnailUrl: json['thumbnailUrl'] as String?,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
      renditions: renditionsList,
      viewCount: (json['viewCount'] as num?)?.toInt() ?? 0,
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
          : DateTime.now(),
      status: json['status'] as String?,
      failureReason: json['failureReason'] as String?,
    );
  }

  bool get isReady => status == null || status == 'READY';
  bool get isFailed => status == 'FAILED';
  bool get isProcessing =>
      status == 'PROCESSING' || status == 'PENDING_UPLOAD';
}

