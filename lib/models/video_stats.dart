class VideoStats {
  final String videoId;
  final int viewCount;
  final int likeCount;
  final int commentCount;
  final bool? likedByMe;

  const VideoStats({
    required this.videoId,
    required this.viewCount,
    required this.likeCount,
    required this.commentCount,
    this.likedByMe,
  });

  factory VideoStats.fromJson(Map<String, dynamic> json) {
    return VideoStats(
      videoId: json['videoId'] as String? ?? '',
      viewCount: (json['viewCount'] as num?)?.toInt() ?? 0,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      likedByMe: json['likedByMe'] as bool?,
    );
  }

  VideoStats copyWith({
    String? videoId,
    int? viewCount,
    int? likeCount,
    int? commentCount,
    bool? likedByMe,
  }) {
    return VideoStats(
      videoId: videoId ?? this.videoId,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedByMe: likedByMe ?? this.likedByMe,
    );
  }
}

class LikeState {
  final bool liked;
  final int likeCount;

  const LikeState({
    required this.liked,
    required this.likeCount,
  });

  factory LikeState.fromJson(Map<String, dynamic> json) {
    return LikeState(
      liked: json['liked'] as bool? ?? false,
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
    );
  }
}

