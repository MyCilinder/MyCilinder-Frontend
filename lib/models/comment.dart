import 'video_detail.dart';

class Comment {
  final String id;
  final String videoId;
  final UserRef author;
  final String body;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.videoId,
    required this.author,
    required this.body,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as String? ?? '',
      videoId: json['videoId'] as String? ?? '',
      author: json['author'] is Map<String, dynamic>
          ? UserRef.fromJson(json['author'] as Map<String, dynamic>)
          : const UserRef(id: '', displayName: 'Usuario'),
      body: json['body'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

class CommentPage {
  final List<Comment> items;
  final String? nextCursor;

  const CommentPage({
    required this.items,
    this.nextCursor,
  });

  factory CommentPage.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>?)
            ?.map((e) => Comment.fromJson(e as Map<String, dynamic>))
            .toList() ??
        <Comment>[];

    return CommentPage(
      items: list,
      nextCursor: json['nextCursor'] as String?,
    );
  }
}

