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
  });

  final String thumbnailUrl;
  final String title;
  final String channelName;
  final String views;
  final String timeAgo;
  final String? videoId;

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
                child: Image.network(
                  thumbnailUrl,
                  fit: BoxFit.cover,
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
