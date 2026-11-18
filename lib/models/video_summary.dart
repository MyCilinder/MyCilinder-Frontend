// video de una lista
class VideoSummary {
  const VideoSummary({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.creatorId,
    required this.creatorName,
    required this.durationSeconds,
    required this.viewCount,
    required this.publishedAt,
  });

  final String id;
  final String title;
  final String thumbnailUrl;
  final String creatorId;
  final String creatorName;
  final int durationSeconds;
  final int viewCount;
  final DateTime publishedAt;

  factory VideoSummary.fromJson(Map<String, dynamic> json) {
    final creator = json['creator'] as Map<String, dynamic>? ?? const {};
    return VideoSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      creatorId: creator['id'] as String? ?? '',
      creatorName: creator['displayName'] as String? ?? '',
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      viewCount: json['viewCount'] as int? ?? 0,
      publishedAt: DateTime.parse(json['publishedAt'] as String),
    );
  }
}
