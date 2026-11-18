import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_problem.dart';
import '../models/comment.dart';
import '../models/playback_access.dart';
import '../models/report.dart';
import '../models/video_detail.dart';
import '../models/video_stats.dart';

class VideoApiService {
  final String baseUrl;
  final http.Client _client;
  final Future<String?> Function()? tokenGetter;

  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://d111111abcdef8.cloudfront.net/api/v1',
  );

  VideoApiService({
    String? baseUrl,
    http.Client? client,
    this.tokenGetter,
  })  : baseUrl = baseUrl ?? defaultBaseUrl,
        _client = client ?? http.Client();

  Future<String> _getAuthToken() async {
    final getter = tokenGetter;
    if (getter != null) {
      final token = await getter();
      if (token != null && token.isNotEmpty) return token;
    }

    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token != null && token.isNotEmpty) return token;
    } catch (e) {
      debugPrint('[VideoApiService] Error fetching Firebase Auth token: $e');
    }

    // Fallback token for authenticated mock/offline testing
    return 'demo-authenticated-jwt-token';
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getAuthToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  void _handleError(http.Response response) {
    final correlationId = response.headers['x-correlation-id'] ??
        response.headers['X-Correlation-Id'] ??
        'unknown';

    ApiProblem problem;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        problem = ApiProblem.fromJson(decoded, headerCorrelationId: correlationId);
      } else {
        problem = ApiProblem(
          type: '/problems/unavailable',
          title: 'Error de servidor',
          status: response.statusCode,
          correlationId: correlationId,
          detail: response.body,
        );
      }
    } catch (_) {
      problem = ApiProblem(
        type: response.statusCode == 404
            ? '/problems/not-found'
            : response.statusCode == 409
                ? '/problems/conflict'
                : response.statusCode == 429
                    ? '/problems/rate-limited'
                    : '/problems/unavailable',
        title: 'Error HTTP ${response.statusCode}',
        status: response.statusCode,
        correlationId: correlationId,
        detail: response.body.isNotEmpty ? response.body : response.reasonPhrase,
      );
    }

    debugPrint(
      '[VideoApiService Error] Status: ${response.statusCode} | '
      'CorrelationId: ${problem.correlationId} | '
      'Type: ${problem.type} | Title: ${problem.title} | Detail: ${problem.detail}',
    );

    throw problem;
  }

  /// GET /videos/{videoId}
  Future<VideoDetail> getVideoDetail(String videoId) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId');
    final response = await _client.get(uri, headers: await _headers());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return VideoDetail.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// GET /videos/{videoId}/playback
  Future<PlaybackAccess> getPlaybackAccess(String videoId) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId/playback');
    final response = await _client.get(uri, headers: await _headers());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return PlaybackAccess.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// POST /videos/{videoId}/views
  Future<void> recordView(String videoId) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId/views');
    final response = await _client.post(uri, headers: await _headers());

    if (response.statusCode == 202 || (response.statusCode >= 200 && response.statusCode < 300)) {
      return;
    }

    _handleError(response);
  }

  /// GET /videos/{videoId}/stats
  Future<VideoStats> getVideoStats(String videoId) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId/stats');
    final response = await _client.get(uri, headers: await _headers());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return VideoStats.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// PUT /videos/{videoId}/like
  Future<LikeState> likeVideo(String videoId) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId/like');
    final response = await _client.put(uri, headers: await _headers());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return LikeState.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// DELETE /videos/{videoId}/like
  Future<LikeState> unlikeVideo(String videoId) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId/like');
    final response = await _client.delete(uri, headers: await _headers());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return LikeState.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// GET /videos/{videoId}/comments
  Future<CommentPage> getComments(
    String videoId, {
    String? cursor,
    int limit = 20,
  }) async {
    final queryParams = <String, String>{'limit': '$limit'};
    if (cursor != null && cursor.isNotEmpty) {
      queryParams['cursor'] = cursor;
    }

    final uri = Uri.parse('$baseUrl/videos/$videoId/comments')
        .replace(queryParameters: queryParams);
    final response = await _client.get(uri, headers: await _headers());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return CommentPage.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// POST /videos/{videoId}/comments
  Future<Comment> createComment(String videoId, String body) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId/comments');
    final response = await _client.post(
      uri,
      headers: await _headers(),
      body: jsonEncode({'body': body}),
    );

    if (response.statusCode == 201 || (response.statusCode >= 200 && response.statusCode < 300)) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Comment.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// POST /reports
  Future<Report> createReport(CreateReportRequest request) async {
    final uri = Uri.parse('$baseUrl/reports');
    final response = await _client.post(
      uri,
      headers: await _headers(),
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 201 || (response.statusCode >= 200 && response.statusCode < 300)) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Report.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }
}
