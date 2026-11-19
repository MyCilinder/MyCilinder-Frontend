import 'package:flutter/material.dart';
import '../screens/play_video_screen.dart';


class VideoCard extends StatelessWidget {
  const VideoCard({
    super.key,
    required this.thumbnailUrl,
    required this.title,
    required this.channelName,
    required this.views,
    required this.timeAgo,
    this.videoId,
    this.durationSeconds,
  });

  final String thumbnailUrl;
  final String title;
  final String channelName;
  final String views;
  final String timeAgo;

  // id del video
  final String? videoId;

  // duracion en segundos
  final int? durationSeconds;

  // duracion mm ss
  String _durationLabel(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$s';
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // entrar al video
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => videoId != null
                ? PlayVideoScreen(videoId: videoId!)
                : const PlayVideoScreen(),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //miniatura
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 2.1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      thumbnailUrl,
                      fit: BoxFit.cover,
                    ),

                    // duracion
                    if (durationSeconds != null)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _durationLabel(durationSeconds!),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // info de la tarjeta
            // Título
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                height: 1.25,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1E1E1E),
              ),
            ),
            const SizedBox(height: 1),
            // Nombre del canal
            Text(
              channelName,
              style: const TextStyle(
                fontSize: 13,
                height: 1.3,
                color: Color(0xFF7A746B),
              ),
            ),
            // Vistas y tiempo
            Text(
              '$views · $timeAgo',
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
}
