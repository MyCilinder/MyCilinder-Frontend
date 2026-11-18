import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../models/video.dart';
import '../providers/video_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/require_account.dart';
import '../widgets/video_card.dart';
import 'feed_screen.dart';

class MyVideosScreen extends StatefulWidget {
  const MyVideosScreen({super.key, this.userName = ''});

  final String userName;

  @override
  State<MyVideosScreen> createState() => _MyVideosScreenState();
}

class _MyVideosScreenState extends State<MyVideosScreen> {
  static const List<Map<String, String>> _myVideos = [
    {
      'thumbnail': 'https://picsum.photos/seed/vid1/640/360',
      'title': 'Mi primer video',
      'channel': 'Mi canal',
      'views': '0 vistas',
      'time': 'hace 1 día',
    },
    {
      'thumbnail': 'https://picsum.photos/seed/vid2/640/360',
      'title': 'Tutorial de Flutter',
      'channel': 'Mi canal',
      'views': '12 vistas',
      'time': 'hace 3 días',
    },
    {
      'thumbnail': 'https://picsum.photos/seed/vid3/640/360',
      'title': 'Vlog del fin de semana',
      'channel': 'Mi canal',
      'views': '45 vistas',
      'time': 'hace 1 semana',
    },
    {
      'thumbnail': 'https://picsum.photos/seed/vid4/640/360',
      'title': 'Receta de tacos al pastor',
      'channel': 'Mi canal',
      'views': '208 vistas',
      'time': 'hace 2 semanas',
    },
  ];

  void _showUploadModal() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedFileName;
    // Variable que se usara en un futura para el bucket
    String? selectedFilePath; 

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF4EFE6),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Color(0xFFD9D2C5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    Text(
                      'Subir video',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1E1E),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // campo nombre
                    const Text(
                      'Nombre',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Color(0xFF1E1E1E)),
                      decoration: InputDecoration(
                        hintText: 'Título del video',
                        hintStyle:
                            const TextStyle(color: Color(0xFF7A746B)),
                        filled: true,
                        fillColor: const Color(0xFFEAE4D9),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFD9D2C5)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFF6B6B6B)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Descripción',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      style: const TextStyle(color: Color(0xFF1E1E1E)),
                      decoration: InputDecoration(
                        hintText: 'Describe tu video...',
                        hintStyle:
                            const TextStyle(color: Color(0xFF7A746B)),
                        filled: true,
                        fillColor: const Color(0xFFEAE4D9),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFD9D2C5)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFF6B6B6B)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Archivo de video',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final files = await FilePicker.pickFiles(
                          type: FileType.video,
                        );
                        if (files.isNotEmpty) {
                          setModalState(() {
                            selectedFileName = files.first.name;
                            selectedFilePath = files.first.path;
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAE4D9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD9D2C5),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.upload_file_rounded,
                                color: Color(0xFF6B6B6B), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                selectedFileName ?? 'Seleccionar archivo...',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: selectedFileName != null
                                      ? const Color(0xFF1E1E1E)
                                      : const Color(0xFF7A746B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<VideoProvider>().saveUploadedVideo(
                                Video(
                                  title: titleController.text,
                                  description: descriptionController.text,
                                  channel: widget.userName.isNotEmpty
                                      ? widget.userName
                                      : 'Mi canal',
                                  videoUrl: selectedFilePath ?? '',
                                ),
                              );
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E1E1E),
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Subir video',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF4EFE6),

      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: const Color(0xFFD9D2C5),
                      child: const Icon(
                        Icons.person,
                        size: 44,
                        color: Color(0xFF1E1E1E),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userName.isNotEmpty
                              ? widget.userName
                              : 'Mi canal',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E1E1E),
                            letterSpacing: -0.4,
                          ),
                        ),
                        const Text(
                          '4 videos',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF7A746B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          // solo cuenta mycilinder
                          if (await requireAccount(context)) {
                            _showUploadModal();
                          }
                        },
                        icon: const Icon(Icons.upload_rounded, size: 18),
                        label: const Text('Subir video'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E1E1E),
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          //implementar luego
                        },
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 18),
                        label: const Text('Borrar videos'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF7A746B),
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: const BorderSide(
                              color: Color(0xFFD9D2C5)),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                  16, 0, 16, MediaQuery.of(context).padding.bottom + 12),
              sliver: SliverList.builder(
                itemCount: _myVideos.length,
                itemBuilder: (context, index) {
                  final video = _myVideos[index];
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

      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onFeedTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => FeedScreen(userName: widget.userName),
            ),
          );
        },
        onMyVideosTap: () {
          
        },
      ),
    );
  }
}
