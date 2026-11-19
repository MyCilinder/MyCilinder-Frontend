import 'package:flutter/material.dart';

import '../models/own_video.dart';
import '../screens/play_video_screen.dart';

class OwnVideoCard extends StatelessWidget {
  final OwnVideo video;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback onToggleSelect;
  final bool isUploading;
  final double? uploadProgress;
  final String? uploadStatusText;

  const OwnVideoCard({
    super.key,
    required this.video,
    this.isSelected = false,
    this.isSelectionMode = false,
    required this.onToggleSelect,
    this.isUploading = false,
    this.uploadProgress,
    this.uploadStatusText,
  });

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return '$count';
  }

  String _formatTimeAgo(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.inSeconds < 60) {
      return 'hace un momento';
    } else if (difference.inMinutes < 60) {
      return 'hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'hace ${difference.inHours} h';
    } else if (difference.inDays < 30) {
      return 'hace ${difference.inDays} d';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  Widget _buildStatusBadge() {
    Color bgColor;
    Color textColor;
    String label;

    switch (video.status) {
      case 'PENDING_UPLOAD':
        bgColor = Colors.amber.shade100;
        textColor = Colors.amber.shade900;
        label = 'Subiendo / Pendiente';
        break;
      case 'PROCESSING':
        bgColor = Colors.blue.shade100;
        textColor = Colors.blue.shade900;
        label = 'Procesando HLS';
        break;
      case 'FAILED':
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade900;
        label = 'Fallo en proceso';
        break;
      case 'HIDDEN':
        bgColor = Colors.grey.shade300;
        textColor = Colors.grey.shade800;
        label = 'Oculto';
        break;
      case 'EXPIRED':
        bgColor = Colors.grey.shade300;
        textColor = Colors.grey.shade800;
        label = 'Expirado';
        break;
      case 'READY':
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      margin: const EdgeInsets.only(top: 4, bottom: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isSelectionMode) {
          onToggleSelect();
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PlayVideoScreen(videoId: video.id),
            ),
          );
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        padding: isSelectionMode
            ? const EdgeInsets.all(8)
            : const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1E1E1E).withValues(alpha: 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: isSelectionMode
              ? Border.all(
                  color: isSelected
                      ? const Color(0xFF1E1E1E)
                      : Colors.transparent,
                  width: 1.5,
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail container or uploading placeholder
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 2.1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (video.thumbnailUrl != null &&
                        video.thumbnailUrl!.isNotEmpty)
                      Image.network(
                        video.thumbnailUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildPlaceholder(),
                      )
                    else
                      _buildPlaceholder(),

                    // Selection overlay icon
                    if (isSelectionMode)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF1E1E1E)
                                : Colors.black.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            isSelected ? Icons.check : null,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),

                    // Uploading progress overlay
                    if (isUploading)
                      Container(
                        color: Colors.black54,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            LinearProgressIndicator(
                              value: uploadProgress,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              uploadStatusText ?? 'Subiendo a S3...',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Video Title
            Text(
              video.title.isNotEmpty ? video.title : 'Sin título',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                height: 1.25,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1E1E1E),
              ),
            ),

            // Status Badge (if not READY)
            _buildStatusBadge(),

            // Failure reason if FAILED
            if (video.isFailed &&
                video.failureReason != null &&
                video.failureReason!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 4),
                child: Text(
                  'Motivo: ${video.failureReason}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade800,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

            const SizedBox(height: 2),

            // Views, likes, and upload date
            Text(
              '${_formatCount(video.viewCount)} vistas • ${_formatCount(video.likeCount)} likes • ${_formatTimeAgo(video.createdAt)}',
              style: const TextStyle(
                fontSize: 13,
                height: 1.3,
                color: Color(0xFF7A746B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFD9D2C5),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              video.isProcessing
                  ? Icons.sync_rounded
                  : video.isFailed
                      ? Icons.error_outline
                      : Icons.videocam_outlined,
              size: 40,
              color: const Color(0xFF7A746B),
            ),
            if (video.isProcessing) ...[
              const SizedBox(height: 6),
              const Text(
                'Procesando video...',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF7A746B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
