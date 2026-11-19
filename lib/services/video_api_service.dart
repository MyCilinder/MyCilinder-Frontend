import 'dart:convert';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_problem.dart';
import '../models/comment.dart';
import '../models/own_video.dart';
import '../models/playback_access.dart';
import '../models/report.dart';
import '../models/upload_models.dart';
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

  /// GET /me/videos (Studio: list my own videos)
  Future<OwnVideoPage> listMyVideos({String? cursor, int limit = 20}) async {
    final queryParams = <String, String>{'limit': '$limit'};
    if (cursor != null && cursor.isNotEmpty) {
      queryParams['cursor'] = cursor;
    }

    final uri = Uri.parse('$baseUrl/me/videos').replace(queryParameters: queryParams);
    final response = await _client.get(uri, headers: await _headers());

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return OwnVideoPage.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// DELETE /videos/{videoId} (Studio: soft delete my video)
  Future<void> deleteVideo(String videoId) async {
    final uri = Uri.parse('$baseUrl/videos/$videoId');
    final response = await _client.delete(uri, headers: await _headers());

    if (response.statusCode == 204 || (response.statusCode >= 200 && response.statusCode < 300)) {
      return;
    }

    _handleError(response);
  }

  /// POST /uploads (Uploads: start an upload)
  Future<UploadInstructions> createUpload(
    CreateUploadRequest request, {
    String? idempotencyKey,
  }) async {
    final uri = Uri.parse('$baseUrl/uploads');
    final headers = await _headers();
    headers['Idempotency-Key'] = idempotencyKey ?? generateUuidV4();

    final response = await _client.post(
      uri,
      headers: headers,
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 201 || (response.statusCode >= 200 && response.statusCode < 300)) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return UploadInstructions.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// POST /uploads/{videoId}/urls (Uploads: get fresh upload URLs)
  Future<UploadInstructions> refreshUploadUrls(
    String videoId, {
    List<int>? partNumbers,
  }) async {
    final uri = Uri.parse('$baseUrl/uploads/$videoId/urls');
    final headers = await _headers();
    final body = partNumbers != null && partNumbers.isNotEmpty
        ? jsonEncode(RefreshUploadUrlsRequest(partNumbers: partNumbers).toJson())
        : null;

    final response = await _client.post(uri, headers: headers, body: body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return UploadInstructions.fromJson(data);
    }

    _handleError(response);
    throw const ApiProblem(
      type: '/problems/unavailable',
      title: 'Unexpected response',
      status: 500,
      correlationId: 'unknown',
    );
  }

  /// POST /uploads/{videoId}/complete (Uploads: complete multipart upload)
  Future<void> completeMultipartUpload(
    String videoId,
    List<CompletedPart> parts,
  ) async {
    final uri = Uri.parse('$baseUrl/uploads/$videoId/complete');
    final response = await _client.post(
      uri,
      headers: await _headers(),
      body: jsonEncode(CompleteMultipartRequest(parts: parts).toJson()),
    );

    if (response.statusCode == 204 || (response.statusCode >= 200 && response.statusCode < 300)) {
      return;
    }

    _handleError(response);
  }

  /// Direct S3 single PUT upload.
  /// NOTE: S3 presigned URLs reject requests if Authorization header is included!
  Future<void> uploadFileToS3({
    required String uploadUrl,
    required List<int> bytes,
    required Map<String, String> requiredHeaders,
  }) async {
    final uri = Uri.parse(uploadUrl);
    final headers = <String, String>{
      'Content-Type': requiredHeaders['Content-Type'] ?? 'video/mp4',
      'Content-Length': requiredHeaders['Content-Length'] ?? '${bytes.length}',
    };

    final response = await _client.put(
      uri,
      headers: headers,
      body: bytes,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw Exception('S3 upload failed with status ${response.statusCode}: ${response.body}');
  }

  /// Direct S3 multipart part upload.
  /// NOTE: S3 presigned URLs reject requests if Authorization header is included!
  Future<String> uploadPartToS3({
    required String partUrl,
    required List<int> partBytes,
  }) async {
    final uri = Uri.parse(partUrl);
    final headers = <String, String>{
      'Content-Length': '${partBytes.length}',
    };

    final response = await _client.put(
      uri,
      headers: headers,
      body: partBytes,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final eTag = response.headers['etag'] ?? response.headers['ETag'];
      if (eTag != null && eTag.isNotEmpty) {
        return eTag;
      }
      throw Exception('S3 part upload missing ETag in response headers');
    }

    throw Exception('S3 part upload failed with status ${response.statusCode}: ${response.body}');
  }

  /// Generates a standard RFC 4122 v4 UUID.
  static String generateUuidV4() {
    final random = Random.secure();
    final values = List<int>.generate(16, (_) => random.nextInt(256));
    values[6] = (values[6] & 0x0f) | 0x40; // v4
    values[8] = (values[8] & 0x3f) | 0x80; // variant
    final hex = values.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }
}
