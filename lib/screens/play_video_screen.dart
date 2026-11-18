import 'package:flutter/material.dart';

import '../widgets/comment_tile.dart';
import '../widgets/require_account.dart';
import '../widgets/video_player.dart';

class PlayVideoScreen extends StatefulWidget {
  const PlayVideoScreen({super.key});

  @override
  State<PlayVideoScreen> createState() => _PlayVideoScreenState();
}

class _PlayVideoScreenState extends State<PlayVideoScreen> {
  final String videoUrl =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';

  bool _showDescription = false;
  bool _isLiked = false;

  final Color backgroundColor = const Color(0xFFF4EFE6);
  final Color textColor = const Color(0xFF1F1F1F);
  final Color subtitleColor = const Color(0xFF6B6B6B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.black,
        toolbarHeight: 8.0,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            height: 220,
            width: double.infinity,
            color: Colors.black,
            child: CustomVideoPlayer(videoUrl: videoUrl),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 20.0,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Mariposa teniendo relaciones extremas con una flor - Muy grafico',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                          height: 1.3,
                        ),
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
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.grey[300],
                      child: Icon(Icons.person, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "CornHub",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            constraints: const BoxConstraints(),
                            onPressed: () async {
                              // solo cuenta mycilinder
                              if (!await requireAccount(context)) return;
                              setState(() {
                                _isLiked = !_isLiked;
                              });
                            },
                            icon: Icon(
                              _isLiked
                                  ? Icons.thumb_up
                                  : Icons.thumb_up_outlined,
                              size: 20,
                              color: textColor,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: Text(
                              "20",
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
                ),

                SizedBox(height: 16),

                AnimatedCrossFade(
                  firstChild: SizedBox.shrink(),
                  secondChild: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Descripción',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'MARIPOSA NO DURA NADA.\nMariposa es captada a escondidas en el acto con una flor, no creerás lo que pasó.\n\nAdvertencia: contenido no apto para todo público, el contenido muestra todo de manera muy gráfica.',
                          style: TextStyle(
                            fontSize: 14,
                            color: textColor.withValues(alpha: 0.8),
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
                ),

                const SizedBox(height: 15),

                Text(
                  "Comentarios",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Divider(),
                const SizedBox(height: 10),
                const CommentTile(
                  username: 'Diego Alonso Martin',
                  comment: 'Que rico, sube mas pofavor.',
                ),
                Divider(endIndent: 300),
                const CommentTile(
                  username: 'Juan_perez',
                  comment: 'No puedo creer lo que acabo de ver, la naturaleza es increíblemente salvaje y gráfica. Definitivamente no apto para sensibles.',
                ),
                Divider(endIndent: 300),
                const CommentTile(
                  username: 'Diego Alonso Martin',
                  comment:
                      'Dia 2, pidiendo que suban mas videos ricos de mariposa.',
                ),
                Divider(endIndent: 300),
                const CommentTile(
                  username: 'Diego Alonso Martin',
                  comment: 'Dia 100, pidiendo que suban mas videos ricos de mariposa. Ya no aguanto mas',
                ),
                Divider(endIndent: 300),
                const CommentTile(
                  username: 'biologo_fan',
                  comment: 'Excelente toma de la mariposa polinizando la flor en cámara lenta.',
                ),
                Divider(endIndent: 300),
                const CommentTile(
                  username: 'biologo_fan',
                  comment: 'Excelente toma de la mariposa polinizando la flor en cámara lenta.',
                ),
                Divider(endIndent: 300),
                const CommentTile(
                  username: 'biologo_fan',
                  comment: 'Excelente toma de la mariposa polinizando la flor en cámara lenta.',
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
