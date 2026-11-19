class OwnVideo {
  final String id;
  final String title;
  final String status;
  final String? failureReason;
  final String? thumbnailUrl;
  final int? durationSeconds;
  final DateTime createdAt;
  final DateTime? publishedAt;
  final int viewCount;
  final int likeCount;
  final int commentCount;

  const OwnVideo({
    required this.id,
    required this.title,
    required this.status,
    this.failureReason,
    this.thumbnailUrl,
    this.durationSeconds,
    required this.createdAt,
    this.publishedAt,
    this.viewCount = 0,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  factory OwnVideo.fromJson(Map<String, dynamic> json) {
    return OwnVideo(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING_UPLOAD',
      failureReason: json['failureReason'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
          : DateTime.now(),
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'] as String)
          : null,
      viewCount: (json['viewCount'] as num?)?.toInt() ?? 0,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'status': status,
    'failureReason': failureReason,
    'thumbnailUrl': thumbnailUrl,
    'durationSeconds': durationSeconds,
    'createdAt': createdAt.toIso8601String(),
    'publishedAt': publishedAt?.toIso8601String(),
    'viewCount': viewCount,
    'likeCount': likeCount,
    'commentCount': commentCount,
  };

  OwnVideo copyWith({
    String? id,
    String? title,
    String? status,
    String? failureReason,
    String? thumbnailUrl,
    int? durationSeconds,
    DateTime? createdAt,
    DateTime? publishedAt,
    int? viewCount,
    int? likeCount,
    int? commentCount,
  }) {
    return OwnVideo(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      failureReason: failureReason ?? this.failureReason,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      publishedAt: publishedAt ?? this.publishedAt,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
    );
  }

  bool get isReady => status == 'READY';
  bool get isProcessing => status == 'PROCESSING';
  bool get isPendingUpload => status == 'PENDING_UPLOAD';
  bool get isFailed => status == 'FAILED';
  bool get isHidden => status == 'HIDDEN';
  bool get isExpired => status == 'EXPIRED';
  bool get isDeleted => status == 'DELETED';
}

class OwnVideoPage {
  final List<OwnVideo> items;
  final String? nextCursor;

  const OwnVideoPage({
    required this.items,
    this.nextCursor,
  });

  factory OwnVideoPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return OwnVideoPage(
      items: rawItems
          .map((e) => OwnVideo.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );
  }
}
