import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/playback_access.dart';

class CustomVideoPlayer extends StatefulWidget {
  final PlaybackAccess? playbackAccess;
  final String? videoUrl;
  final VoidCallback? onPlaybackStarted;
  final Future<PlaybackAccess?> Function()? onRenewPlaybackAccess;

  const CustomVideoPlayer({
    super.key,
    this.playbackAccess,
    this.videoUrl,
    this.onPlaybackStarted,
    this.onRenewPlaybackAccess,
  });

  @override
  State<CustomVideoPlayer> createState() => _CustomVideoPlayerState();
}

class _CustomVideoPlayerState extends State<CustomVideoPlayer> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  bool _isInitializing = false;
  bool _isRenewingCookies = false;
  bool _hasTriggeredPlaybackStarted = false;
  Duration _lastKnownPosition = Duration.zero;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startPlayer();
  }

  @override
  void didUpdateWidget(CustomVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldUrl = oldWidget.playbackAccess?.masterPlaylistUrl ?? oldWidget.videoUrl;
    final newUrl = widget.playbackAccess?.masterPlaylistUrl ?? widget.videoUrl;

    if (oldUrl != newUrl ||
        oldWidget.playbackAccess?.cookies.policy !=
            widget.playbackAccess?.cookies.policy) {
      _startPlayer();
    }
  }

  Future<void> _startPlayer({Duration? seekToPosition}) async {
    final access = widget.playbackAccess;
    final fallbackUrl = widget.videoUrl;

    if (access == null && (fallbackUrl == null || fallbackUrl.isEmpty)) {
      return;
    }

    if (access != null) {
      await _initializeWithAccess(access, seekToPosition: seekToPosition);
    } else if (fallbackUrl != null) {
      await _initializeWithUrl(fallbackUrl, seekToPosition: seekToPosition);
    }
  }

  Future<void> _initializeWithAccess(
    PlaybackAccess access, {
    Duration? seekToPosition,
  }) async {
    final headers = <String, String>{
      'Cookie': access.cookies.toCookieHeader(),
    };
    await _initController(
      url: access.masterPlaylistUrl,
      headers: headers,
      seekToPosition: seekToPosition,
    );
  }

  Future<void> _initializeWithUrl(
    String url, {
    Duration? seekToPosition,
  }) async {
    await _initController(
      url: url,
      headers: const {},
      seekToPosition: seekToPosition,
    );
  }

  Future<void> _initController({
    required String url,
    required Map<String, String> headers,
    Duration? seekToPosition,
  }) async {
    if (!mounted) return;
    setState(() {
      _isInitializing = true;
      _errorMessage = null;
    });

    try {
      await _disposeControllers();

      final controller = VideoPlayerController.networkUrl(
        Uri.parse(url),
        httpHeaders: headers,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );

      _videoPlayerController = controller;
      await controller.initialize();

      controller.addListener(_playerListener);

      final chewie = ChewieController(
        videoPlayerController: controller,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: Colors.red,
          handleColor: Colors.redAccent,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.white,
        ),
      );

      _chewieController = chewie;

      if (seekToPosition != null && seekToPosition > Duration.zero) {
        await controller.seekTo(seekToPosition);
        await controller.play();
      }
    } catch (e) {
      debugPrint('[CustomVideoPlayer] Player initialization error: $e');
      _errorMessage = 'No se pudo reproducir el video. Reintentando...';

      // If expired, attempt renewal
      if (widget.playbackAccess?.isExpired == true &&
          widget.onRenewPlaybackAccess != null) {
        await _renewAndResume();
        return;
      }
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  void _playerListener() {
    final controller = _videoPlayerController;
    if (controller == null) return;

    if (controller.value.isInitialized) {
      _lastKnownPosition = controller.value.position;
    }

    // Trigger view count once when playback effectively starts
    if (controller.value.isPlaying && !_hasTriggeredPlaybackStarted) {
      _hasTriggeredPlaybackStarted = true;
      widget.onPlaybackStarted?.call();
    }

    // Handle mid-playback expiry or resuming after pause > 2 hours
    if (widget.playbackAccess?.isExpired == true && !_isRenewingCookies) {
      _renewAndResume();
      return;
    }

    // Handle playback errors caused by cookie expiry
    if (controller.value.hasError && !_isRenewingCookies) {
      debugPrint(
        '[CustomVideoPlayer] Error detected in controller: ${controller.value.errorDescription}',
      );
      _renewAndResume();
    }
  }

  /// Automatically renews signed cookies and resumes playback at previous position
  Future<void> _renewAndResume() async {
    if (_isRenewingCookies || widget.onRenewPlaybackAccess == null) return;
    _isRenewingCookies = true;
    if (mounted) setState(() {});

    try {
      debugPrint('[CustomVideoPlayer] Renewing playback access cookies...');
      final newAccess = await widget.onRenewPlaybackAccess!();
      if (newAccess != null && mounted) {
        final resumePosition = _lastKnownPosition;
        await _initializeWithAccess(newAccess, seekToPosition: resumePosition);
      }
    } catch (e) {
      debugPrint('[CustomVideoPlayer] Error renewing cookies: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al renovar la sesión de reproducción.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRenewingCookies = false;
        });
      }
    }
  }

  Future<void> _disposeControllers() async {
    _videoPlayerController?.removeListener(_playerListener);
    final oldChewie = _chewieController;
    final oldVp = _videoPlayerController;
    _chewieController = null;
    _videoPlayerController = null;
    oldChewie?.dispose();
    await oldVp?.dispose();
  }

  @override
  void dispose() {
    _videoPlayerController?.removeListener(_playerListener);
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isRenewingCookies) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 12),
              Text(
                'Renovando sesión de reproducción...',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    if (_isInitializing) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (_errorMessage != null &&
        (_chewieController == null ||
            !_chewieController!.videoPlayerController.value.isInitialized)) {
      return Container(
        color: Colors.black,
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.white70, size: 36),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _startPlayer(seekToPosition: _lastKnownPosition),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white24,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_chewieController != null &&
        _chewieController!.videoPlayerController.value.isInitialized) {
      return Chewie(controller: _chewieController!);
    }

    return Container(
      color: Colors.black,
      child: const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}
