import 'package:flutter/foundation.dart';

import '../models/api_problem.dart';
import '../models/own_video.dart';
import '../models/upload_models.dart';
import '../services/video_api_service.dart';

class MyVideosProvider extends ChangeNotifier {
  final VideoApiService _apiService;

  MyVideosProvider({VideoApiService? apiService})
      : _apiService = apiService ?? VideoApiService();

  List<OwnVideo> _videos = [];
  String? _nextCursor;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isDeleting = false;
  ApiProblem? _error;

  // Selection mode
  bool _isSelectionMode = false;
  final Set<String> _selectedVideoIds = {};

  // Upload state (enforces 1 upload at a time due to 1 upload/min rate limit & 5/day quota)
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _uploadingTitle;
  String? _uploadStatusText;
  OwnVideo? _temporaryVideo;

  List<OwnVideo> get videos => List.unmodifiable(_videos);
  String? get nextCursor => _nextCursor;
  bool get hasMore => _nextCursor != null;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isDeleting => _isDeleting;
  ApiProblem? get error => _error;

  bool get isSelectionMode => _isSelectionMode;
  Set<String> get selectedVideoIds => Set.unmodifiable(_selectedVideoIds);
  int get selectedCount => _selectedVideoIds.length;

  bool get isUploading => _isUploading;
  double get uploadProgress => _uploadProgress;
  String? get uploadingTitle => _uploadingTitle;
  String? get uploadStatusText => _uploadStatusText;
  OwnVideo? get temporaryVideo => _temporaryVideo;

  /// Loads the first page of videos (GET /me/videos)
  Future<void> loadInitial() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final page = await _apiService.listMyVideos(limit: 20);
      _videos = List.from(page.items);
      _nextCursor = page.nextCursor;

      // Keep temporary upload card at top if upload is active
      if (_temporaryVideo != null && !_videos.any((v) => v.id == _temporaryVideo!.id)) {
        _videos.insert(0, _temporaryVideo!);
      }
    } on ApiProblem catch (e) {
      _error = e;
      debugPrint('[MyVideosProvider] Error loading videos: $e');
    } catch (e, stack) {
      debugPrint('[MyVideosProvider] Unexpected error: $e\n$stack');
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

  /// Loads the next page for infinite scroll
  Future<void> loadMore() async {
    if (_isLoadingMore || _nextCursor == null) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _apiService.listMyVideos(
        cursor: _nextCursor,
        limit: 20,
      );
      _videos.addAll(page.items);
      _nextCursor = page.nextCursor;
    } on ApiProblem catch (e) {
      debugPrint('[MyVideosProvider] Error loading more videos: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Selection mode controls
  void toggleSelectionMode() {
    _isSelectionMode = !_isSelectionMode;
    if (!_isSelectionMode) {
      _selectedVideoIds.clear();
    }
    notifyListeners();
  }

  void toggleSelect(String videoId) {
    if (_selectedVideoIds.contains(videoId)) {
      _selectedVideoIds.remove(videoId);
    } else {
      _selectedVideoIds.add(videoId);
    }
    notifyListeners();
  }

  void selectAll() {
    _selectedVideoIds.addAll(_videos.map((v) => v.id));
    notifyListeners();
  }

  void clearSelection() {
    _selectedVideoIds.clear();
    _isSelectionMode = false;
    notifyListeners();
  }

  /// Deletes selected videos (DELETE /videos/{videoId} for each)
  Future<int> deleteSelectedVideos() async {
    if (_selectedVideoIds.isEmpty) return 0;

    _isDeleting = true;
    notifyListeners();

    final toDelete = List<String>.from(_selectedVideoIds);
    final deleted = <String>[];
    final errors = <String>[];

    for (final id in toDelete) {
      try {
        await _apiService.deleteVideo(id);
        deleted.add(id);
      } on ApiProblem catch (e) {
        debugPrint('[MyVideosProvider] Failed to delete video $id: $e');
        errors.add(e.title);
      } catch (e) {
        debugPrint('[MyVideosProvider] Unexpected delete error for $id: $e');
        errors.add(e.toString());
      }
    }

    _videos.removeWhere((v) => deleted.contains(v.id));
    _selectedVideoIds.removeAll(deleted);
    if (_selectedVideoIds.isEmpty) {
      _isSelectionMode = false;
    }
    _isDeleting = false;
    notifyListeners();

    return deleted.length;
  }

  /// Uploads a video via POST /uploads + direct S3 PUT / MULTIPART + complete
  Future<void> uploadVideo({
    required CreateUploadRequest request,
    required List<int> fileBytes,
  }) async {
    if (_isUploading) {
      throw const ApiProblem(
        type: '/problems/conflict',
        title: 'Subida en curso',
        status: 409,
        correlationId: 'client-conflict',
        detail: 'Ya existe una subida en proceso. Espera a que termine.',
      );
    }

    _isUploading = true;
    _uploadProgress = 0.05;
    _uploadingTitle = request.title;
    _uploadStatusText = 'Iniciando subida...';

    // Insert temporary card at the top of the list
    final tempId = 'temp-${DateTime.now().millisecondsSinceEpoch}';
    _temporaryVideo = OwnVideo(
      id: tempId,
      title: request.title,
      status: 'PENDING_UPLOAD',
      thumbnailUrl: null,
      durationSeconds: request.durationSeconds,
      createdAt: DateTime.now(),
    );
    _videos.insert(0, _temporaryVideo!);
    notifyListeners();

    try {
      // 1. POST /uploads with unique Idempotency-Key
      final instructions = await _apiService.createUpload(request);
      final realVideoId = instructions.videoId;

      // Update temporary video card with real videoId
      final tempIndex = _videos.indexWhere((v) => v.id == tempId);
      if (tempIndex != -1) {
        _temporaryVideo = _temporaryVideo!.copyWith(id: realVideoId);
        _videos[tempIndex] = _temporaryVideo!;
        notifyListeners();
      }

      // 2. Perform direct S3 upload (Single PUT or Multipart)
      if (instructions.isSinglePut) {
        _uploadStatusText = 'Subiendo archivo a S3...';
        _uploadProgress = 0.3;
        notifyListeners();

        await _apiService.uploadFileToS3(
          uploadUrl: instructions.uploadUrl!,
          bytes: fileBytes,
          requiredHeaders: instructions.requiredHeaders ??
              {
                'Content-Type': request.contentType,
                'Content-Length': '${fileBytes.length}',
              },
        );

        _uploadProgress = 0.95;
        _uploadStatusText = 'Finalizando subida...';
        notifyListeners();
      } else {
        // Multipart upload
        _uploadStatusText = 'Subiendo fragmentos a S3...';
        notifyListeners();

        final partSize = instructions.partSizeBytes ?? (64 * 1024 * 1024); // 64 MB default
        final parts = instructions.parts;
        final completedParts = <CompletedPart>[];

        for (int i = 0; i < parts.length; i++) {
          final part = parts[i];
          final start = (part.partNumber - 1) * partSize;
          final end = (start + partSize > fileBytes.length)
              ? fileBytes.length
              : start + partSize;

          if (start >= fileBytes.length) break;

          final partBytes = fileBytes.sublist(start, end);

          _uploadStatusText = 'Subiendo parte ${part.partNumber} de ${parts.length}...';
          _uploadProgress = 0.1 + (0.8 * (i / parts.length));
          notifyListeners();

          final eTag = await _apiService.uploadPartToS3(
            partUrl: part.url,
            partBytes: partBytes,
          );

          completedParts.add(
            CompletedPart(partNumber: part.partNumber, eTag: eTag),
          );
        }

        // Complete multipart upload
        _uploadStatusText = 'Ensamblando archivo en S3...';
        _uploadProgress = 0.92;
        notifyListeners();

        await _apiService.completeMultipartUpload(realVideoId, completedParts);
      }

      // 3. Mark video as PROCESSING in list
      final idx = _videos.indexWhere((v) => v.id == realVideoId || v.id == tempId);
      if (idx != -1) {
        _videos[idx] = _videos[idx].copyWith(
          id: realVideoId,
          status: 'PROCESSING',
        );
      }
      _temporaryVideo = null;
      _uploadProgress = 1.0;
      _uploadStatusText = '¡Subida completada!';
      notifyListeners();
    } on ApiProblem {
      // Remove temporary card on API failure
      _videos.removeWhere((v) => v.id == tempId);
      _temporaryVideo = null;
      notifyListeners();
      rethrow;
    } catch (e, stack) {
      debugPrint('[MyVideosProvider] Upload error: $e\n$stack');
      _videos.removeWhere((v) => v.id == tempId);
      _temporaryVideo = null;
      notifyListeners();
      throw ApiProblem(
        type: '/problems/unavailable',
        title: 'Fallo al subir el archivo',
        status: 500,
        correlationId: 'upload-error',
        detail: e.toString(),
      );
    } finally {
      _isUploading = false;
      _uploadingTitle = null;
      _uploadStatusText = null;
      notifyListeners();
    }
  }
}
