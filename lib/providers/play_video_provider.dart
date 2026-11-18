import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/comment.dart';
import '../models/playback_access.dart';
import '../models/report.dart';
import '../models/video_detail.dart';
import '../models/video_stats.dart';
import '../services/video_api_service.dart';

class PlayVideoProvider extends ChangeNotifier {
  final VideoApiService _apiService;
  final String videoId;

  PlayVideoProvider({
    required this.videoId,
    VideoApiService? apiService,
  }) : _apiService = apiService ?? VideoApiService();

  VideoDetail? _videoDetail;
  VideoStats? _videoStats;
  PlaybackAccess? _playbackAccess;
  List<Comment> _comments = [];
  String? _nextCommentsCursor;

  bool _isLoading = true;
  bool _isLoadingComments = false;
  bool _isLoadingMoreComments = false;
  bool _isSubmittingComment = false;
  bool _isSubmittingReport = false;
  bool _isTogglingLike = false;
  bool _hasRecordedView = false;

  ApiProblem? _error;
  ApiProblem? _playbackError;
  int? _retryAfterSeconds;

  VideoDetail? get videoDetail => _videoDetail;
  VideoStats? get videoStats => _videoStats;
  PlaybackAccess? get playbackAccess => _playbackAccess;
  List<Comment> get comments => List.unmodifiable(_comments);
  String? get nextCommentsCursor => _nextCommentsCursor;
  bool get hasMoreComments => _nextCommentsCursor != null;

  bool get isLoading => _isLoading;
  bool get isLoadingComments => _isLoadingComments;
  bool get isLoadingMoreComments => _isLoadingMoreComments;
  bool get isSubmittingComment => _isSubmittingComment;
  bool get isSubmittingReport => _isSubmittingReport;
  bool get isTogglingLike => _isTogglingLike;
  bool get hasRecordedView => _hasRecordedView;

  ApiProblem? get error => _error;
  ApiProblem? get playbackError => _playbackError;
  int? get retryAfterSeconds => _retryAfterSeconds;

  /// Loads video detail, stats, playback access, and comments concurrently
  Future<void> init() async {
    _isLoading = true;
    _error = null;
    _playbackError = null;
    notifyListeners();

    try {
      // 1. Fetch video detail first or in parallel
      try {
        _videoDetail = await _apiService.getVideoDetail(videoId);
      } on ApiProblem catch (e) {
        _error = e;
        _isLoading = false;
        notifyListeners();
        return;
      }

      // 2. Fetch playback access
      try {
        _playbackAccess = await _apiService.getPlaybackAccess(videoId);
      } on ApiProblem catch (e) {
        // Owner accessing non-ready video returns 409
        _playbackError = e;
      }

      // 3. Fetch stats
      try {
        _videoStats = await _apiService.getVideoStats(videoId);
      } on ApiProblem catch (e) {
        debugPrint('[PlayVideoProvider] Stats error: $e');
        // Fallback stats using detail if available
        _videoStats = VideoStats(
          videoId: videoId,
          viewCount: _videoDetail?.viewCount ?? 0,
          likeCount: 0,
          commentCount: 0,
          likedByMe: false,
        );
      }

      // 4. Initial comments page
      await _loadInitialComments();
    } catch (e, stack) {
      debugPrint('[PlayVideoProvider] Unexpected error during init: $e\n$stack');
      _error = ApiProblem(
        type: '/problems/unavailable',
        title: 'Error de carga',
        status: 500,
        correlationId: 'client-error',
        detail: e.toString(),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadInitialComments() async {
    _isLoadingComments = true;
    notifyListeners();
    try {
      final page = await _apiService.getComments(videoId, limit: 20);
      _comments = page.items;
      _nextCommentsCursor = page.nextCursor;
    } on ApiProblem catch (e) {
      debugPrint('[PlayVideoProvider] Initial comments error: $e');
    } finally {
      _isLoadingComments = false;
      notifyListeners();
    }
  }

  /// Renews playback access cookies when expired (e.g. mid-session or resume after 2 hours)
  Future<PlaybackAccess?> renewPlaybackAccess() async {
    try {
      final newAccess = await _apiService.getPlaybackAccess(videoId);
      _playbackAccess = newAccess;
      _playbackError = null;
      notifyListeners();
      return newAccess;
    } on ApiProblem catch (e) {
      _playbackError = e;
      notifyListeners();
      return null;
    }
  }

  /// Records a view once when playback begins (isPlaying == true)
  Future<void> recordViewOnce() async {
    if (_hasRecordedView) return;
    _hasRecordedView = true;

    try {
      await _apiService.recordView(videoId);
      if (_videoStats != null) {
        _videoStats = _videoStats!.copyWith(
          viewCount: _videoStats!.viewCount + 1,
        );
        notifyListeners();
      }
    } on ApiProblem catch (e) {
      debugPrint('[PlayVideoProvider] Record view ignored error: $e');
    }
  }

  /// Toggles like state idempotently
  Future<void> toggleLike() async {
    if (_isTogglingLike) return;
    _isTogglingLike = true;
    notifyListeners();

    final currentLiked = _videoStats?.likedByMe ?? false;
    try {
      final result = currentLiked
          ? await _apiService.unlikeVideo(videoId)
          : await _apiService.likeVideo(videoId);

      _videoStats = _videoStats?.copyWith(
            likedByMe: result.liked,
            likeCount: result.likeCount,
          ) ??
          VideoStats(
            videoId: videoId,
            viewCount: _videoDetail?.viewCount ?? 0,
            likeCount: result.likeCount,
            commentCount: 0,
            likedByMe: result.liked,
          );
    } on ApiProblem catch (e) {
      debugPrint('[PlayVideoProvider] Like toggle error: $e');
    } finally {
      _isTogglingLike = false;
      notifyListeners();
    }
  }

  /// Loads next page of comments
  Future<void> loadMoreComments() async {
    if (_isLoadingMoreComments || _nextCommentsCursor == null) return;
    _isLoadingMoreComments = true;
    notifyListeners();

    try {
      final page = await _apiService.getComments(
        videoId,
        cursor: _nextCommentsCursor,
        limit: 20,
      );
      _comments = [..._comments, ...page.items];
      _nextCommentsCursor = page.nextCursor;
    } on ApiProblem catch (e) {
      debugPrint('[PlayVideoProvider] Load more comments error: $e');
    } finally {
      _isLoadingMoreComments = false;
      notifyListeners();
    }
  }

  /// Posts a new flat text comment
  Future<bool> postComment(String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty || trimmed.length > 1000) return false;

    _isSubmittingComment = true;
    notifyListeners();

    try {
      final newComment = await _apiService.createComment(videoId, trimmed);
      _comments = [newComment, ..._comments];
      if (_videoStats != null) {
        _videoStats = _videoStats!.copyWith(
          commentCount: _videoStats!.commentCount + 1,
        );
      }
      return true;
    } on ApiProblem catch (e) {
      debugPrint('[PlayVideoProvider] Post comment error: $e');
      rethrow;
    } finally {
      _isSubmittingComment = false;
      notifyListeners();
    }
  }

  /// Reports a video or comment
  Future<Report> reportTarget({
    required String targetType,
    required String targetId,
    required String reason,
    String? details,
  }) async {
    _isSubmittingReport = true;
    notifyListeners();

    try {
      final report = await _apiService.createReport(
        CreateReportRequest(
          targetType: targetType,
          targetId: targetId,
          reason: reason,
          details: details,
        ),
      );
      return report;
    } finally {
      _isSubmittingReport = false;
      notifyListeners();
    }
  }
}

