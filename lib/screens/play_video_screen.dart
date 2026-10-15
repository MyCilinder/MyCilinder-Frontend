import 'package:flutter/material.dart';
import '../widgets/video_player.dart';

class PlayVideoScreen extends StatelessWidget {
  const PlayVideoScreen({super.key});

  final String videoUrl = 
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sección de Video'),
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
              padding: const EdgeInsets.all(16.0),
              children: const [
                Text(
                  'Mariposa teniendo relaciones super extremas con una flor(Muy grafico)',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  'MARIPOSA NO DURA NADA.\nMariposa es captada a escondidas en el acto con una flor, no creeras lo que paso.\n\nAdvertencia: contenido no apto para todo publico, el contenido muestra todo de manera muy grafica',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}