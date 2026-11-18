import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/video_detail.dart';
import '../providers/play_video_provider.dart';
import '../widgets/comment_tile.dart';
import '../widgets/report_dialog.dart';
import '../widgets/video_player.dart';
import '../widgets/video_status_view.dart';

class PlayVideoScreen extends StatelessWidget {
  final String videoId;

  const PlayVideoScreen({
    super.key,
    this.videoId = '8d0c5e2a-3b4f-4a8e-9c1d-2f6b7a8e9d01',
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PlayVideoProvider(videoId: videoId)..init(),
      child: const _PlayVideoScreenContent(),
    );
  }
}

class _PlayVideoScreenContent extends StatefulWidget {
  const _PlayVideoScreenContent();

  @override
  State<_PlayVideoScreenContent> createState() =>
      _PlayVideoScreenContentState();
}

class _PlayVideoScreenContentState extends State<_PlayVideoScreenContent> {
  bool _showDescription = false;
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();

  final Color backgroundColor = const Color(0xFFF4EFE6);
  final Color textColor = const Color(0xFF1F1F1F);
  final Color subtitleColor = const Color(0xFF7A746B);

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return '$count';
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  void _onReportVideo(PlayVideoProvider provider) {
    ReportDialog.show(
      context: context,
      targetType: 'VIDEO',
      targetId: provider.videoId,
      onSubmit: provider.reportTarget,
    );
  }

  void _onReportComment(PlayVideoProvider provider, String commentId) {
    ReportDialog.show(
      context: context,
      targetType: 'COMMENT',
      targetId: commentId,
      onSubmit: provider.reportTarget,
    );
  }

  Future<void> _submitComment(PlayVideoProvider provider) async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      final success = await provider.postComment(text);
      if (success) {
        _commentController.clear();
        _commentFocusNode.unfocus();
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Error al publicar comentario: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlayVideoProvider>();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.black,
        toolbarHeight: 48.0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          provider.videoDetail?.title ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          if (provider.videoDetail != null)
            IconButton(
              icon: const Icon(Icons.flag_outlined, color: Colors.white),
              tooltip: 'Reportar video',
              onPressed: () => _onReportVideo(provider),
            ),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(PlayVideoProvider provider) {
    if (provider.isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Color(0xFF1F1F1F)),
            const SizedBox(height: 16),
            Text(
              'Cargando video...',
              style: TextStyle(color: subtitleColor, fontSize: 14),
            ),
          ],
        ),
      );
    }

    // Critical error (e.g. 404 Not Found, or severe unhandled error)
    if (provider.error != null && provider.videoDetail == null) {
      return VideoStatusView(
        error: provider.error,
        videoDetail: provider.videoDetail,
        onRetry: provider.init,
      );
    }

    final detail = provider.videoDetail;

    // Check if video is not ready (e.g. owner viewing PENDING_UPLOAD, PROCESSING, FAILED -> 409)
    if (detail != null && !detail.isReady) {
      return Column(
        children: [
          Container(
            height: 220,
            width: double.infinity,
            color: Colors.black,
            child: VideoStatusView(
              error: provider.playbackError,
              videoDetail: detail,
              onRetry: provider.init,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildTitleRow(detail),
                const SizedBox(height: 12),
                _buildCreatorRow(provider, detail),
                const SizedBox(height: 16),
                _buildDescriptionBox(detail),
              ],
            ),
          ),
        ],
      );
    }

    // Normal ready video playback
    return Column(
      children: [
        // Video Player Box
        Container(
          height: 220,
          width: double.infinity,
          color: Colors.black,
          child: provider.playbackError != null
              ? VideoStatusView(
                  error: provider.playbackError,
                  videoDetail: detail,
                  onRetry: provider.renewPlaybackAccess,
                )
              : CustomVideoPlayer(
                  playbackAccess: provider.playbackAccess,
                  onPlaybackStarted: provider.recordViewOnce,
                  onRenewPlaybackAccess: provider.renewPlaybackAccess,
                ),
        ),

        // Scrollable Video Details & Comments
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 16.0,
            ),
            children: [
              if (detail != null) ...[
                _buildTitleRow(detail),
                const SizedBox(height: 12),
                _buildCreatorRow(provider, detail),
                const SizedBox(height: 16),
                _buildDescriptionBox(detail),
                const SizedBox(height: 20),
              ],
              _buildCommentsSection(provider),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitleRow(VideoDetail detail) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detail.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  height: 1.3,
                ),
              ),
              if (detail.renditions.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: detail.renditions.map((r) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        r,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: subtitleColor,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () {
            setState(() {
              _showDescription = !_showDescription;
            });
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _showDescription
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 28,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCreatorRow(PlayVideoProvider provider, VideoDetail detail) {
    final stats = provider.videoStats;
    final isLiked = stats?.likedByMe ?? false;
    final likeCount = stats?.likeCount ?? 0;
    final viewCount = stats?.viewCount ?? detail.viewCount;

    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFFD9D2C5),
          child: Text(
            detail.creator.displayName.isNotEmpty
                ? detail.creator.displayName[0].toUpperCase()
                : 'U',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F1F1F),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detail.creator.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_formatCount(viewCount)} vistas',
                style: TextStyle(
                  fontSize: 12,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                constraints: const BoxConstraints(),
                onPressed: provider.isTogglingLike ? null : provider.toggleLike,
                icon: Icon(
                  isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                  size: 20,
                  color: isLiked ? Colors.blueAccent : textColor,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14.0),
                child: Text(
                  _formatCount(likeCount),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionBox(VideoDetail detail) {
    return AnimatedCrossFade(
      firstChild: const SizedBox.shrink(),
      secondChild: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Descripción',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                if (detail.publishedAt != null)
                  Text(
                    _formatDate(detail.publishedAt!),
                    style: TextStyle(
                      fontSize: 12,
                      color: subtitleColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              detail.description.isNotEmpty
                  ? detail.description
                  : 'Sin descripción.',
              style: TextStyle(
                fontSize: 14,
                color: textColor.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      crossFadeState: _showDescription
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildCommentsSection(PlayVideoProvider provider) {
    final commentCount = provider.videoStats?.commentCount ?? provider.comments.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comentarios (${_formatCount(commentCount)})',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const Divider(),
        const SizedBox(height: 8),

        // New comment input
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                focusNode: _commentFocusNode,
                maxLength: 1000,
                decoration: InputDecoration(
                  hintText: 'Añade un comentario...',
                  counterText: '',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFEAE4D9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: provider.isSubmittingComment
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              color: textColor,
              onPressed: provider.isSubmittingComment
                  ? null
                  : () => _submitComment(provider),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Comments list
        if (provider.isLoadingComments)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(),
            ),
          )
        else if (provider.comments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Center(
              child: Text(
                'No hay comentarios todavía. ¡Sé el primero!',
                style: TextStyle(color: subtitleColor, fontSize: 14),
              ),
            ),
          )
        else ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.comments.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final comment = provider.comments[index];
              return CommentTile(
                username: comment.author.displayName,
                comment: comment.body,
                createdAt: comment.createdAt,
                onReport: () => _onReportComment(provider, comment.id),
              );
            },
          ),
          if (provider.hasMoreComments) ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: provider.isLoadingMoreComments
                    ? null
                    : provider.loadMoreComments,
                child: provider.isLoadingMoreComments
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Cargar más comentarios',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}
