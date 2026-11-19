import 'package:flutter/material.dart';

class CommentTile extends StatelessWidget {
  final String username;
  final String comment;
  final DateTime? createdAt;
  final VoidCallback? onReport;

  const CommentTile({
    super.key,
    required this.username,
    required this.comment,
    this.createdAt,
    this.onReport,
  });

  String _formatTimeAgo(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inSeconds < 60) {
      return 'hace un momento';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return 'hace $mins min';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'hace $hours h';
    } else if (difference.inDays < 30) {
      final days = difference.inDays;
      return 'hace $days d';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: CircleAvatar(
              radius: 14,
              backgroundColor: const Color(0xFFD9D2C5),
              child: Text(
                username.isNotEmpty ? username[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F1F1F),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              '@$username',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF1F1F1F),
                              ),
                            ),
                          ),
                          if (createdAt != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              '• ${_formatTimeAgo(createdAt!)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF7A746B),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (onReport != null)
                      IconButton(
                        icon: const Icon(
                          Icons.flag_outlined,
                          size: 16,
                          color: Color(0xFF7A746B),
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: 'Reportar comentario',
                        onPressed: onReport,
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  comment,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.3,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
