import 'package:flutter/material.dart';
import '../widgets/video_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../services/cognito_auth.dart';
import 'account_screen.dart';
import 'cognito_account_screen.dart';
import 'my_videos_screen.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key, this.userName = ''});

  final String userName;

  //mierda hardcodeada para videos
  static const List<Map<String, String>> _videos = [
    {
      'thumbnail': 'https://picsum.photos/seed/road/640/360',
      'title': 'Viajando por Andorra',
      'channel': 'Deroo Travel',
      'views': '256K vistas',
      'time': 'hace 2 horas',
    },
    {
      'thumbnail': 'https://picsum.photos/seed/livingroom/640/360',
      'title': 'Contenido Slow-Living',
      'channel': 'Jony Samher',
      'views': '2.7K vistas',
      'time': 'hace 1 hora',
    },
    {
      'thumbnail': 'https://picsum.photos/seed/mountain/640/360',
      'title': 'Amanecer en las montañas',
      'channel': 'Nature Lab',
      'views': '48K vistas',
      'time': 'hace 5 horas',
    },
    {
      'thumbnail': 'https://picsum.photos/seed/coffee/640/360',
      'title': 'Cómo preparar el café perfecto',
      'channel': 'Morning Brew',
      'views': '91K vistas',
      'time': 'hace 1 día',
    },
    {
      'thumbnail': 'https://picsum.photos/seed/city/640/360',
      'title': 'Una noche en la ciudad',
      'channel': 'Urban Walks',
      'views': '12K vistas',
      'time': 'hace 3 días',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // deja que la lista pase por debajo de la hudbar para que se vea el desenfoque
      extendBody: true,
      backgroundColor: Color(0xFFF4EFE6),

      //cuerpo
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Row(
                  children: [
                    // logo: cuadro con ícono de play + nombre
                    Container(
                      width: 30,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Color(0xFF6B6B6B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'MyCilinder',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1E1E),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),

                    // perfil
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CognitoAuth.instance.isLoggedIn
                                ? const CognitoAccountScreen()
                                : const AccountScreen(),
                          ),
                        );
                      },
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: Color(0xFFD9D2C5),
                        child: const Icon(
                          Icons.person,
                          size: 22,
                          color: Color(0xFF1E1E1E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),


            //barra de busqueda
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: TextField(
                  style: const TextStyle(color: Color(0xFF1E1E1E)),
                  decoration: InputDecoration(
                    hintText: 'Buscar en MyCilinder',
                    hintStyle: const TextStyle(color: Color(0xFF7A746B)),
                    prefixIcon: const Icon(Icons.search,
                        color: Color(0xFF7A746B)),
                    filled: true,
                    fillColor: Color(0xFFEAE4D9),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFD9D2C5)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF6B6B6B)),
                    ),
                  ),
                ),
              ),
            ),

            // ---------- Lista de videos (usa VideoCard) ----------
            SliverPadding(
              // abajo: alto de la hudbar + 12, para que el último video no quede tapado
              padding: EdgeInsets.fromLTRB(
                  16, 0, 16, MediaQuery.of(context).padding.bottom + 12),
              sliver: SliverList.builder(
                itemCount: _videos.length,
                itemBuilder: (context, index) {
                  final video = _videos[index];
                  return VideoCard(
                    thumbnailUrl: video['thumbnail']!,
                    title: video['title']!,
                    channelName: video['channel']!,
                    views: video['views']!,
                    timeAgo: video['time']!,
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // hudbar: transparente con desenfoque (el contenido pasa por debajo)
      bottomNavigationBar: BottomNavBar(
        currentIndex: 0,
        onFeedTap: () {
          // ya estamos en Feed, no hace nada jijijija
        },
        onMyVideosTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => MyVideosScreen(userName: userName),
            ),
          );
        },
      ),
    );
  }
}
