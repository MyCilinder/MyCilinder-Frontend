import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/my_videos_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/own_video_card.dart';
import '../widgets/upload_video_modal.dart';
import 'feed_screen.dart';

class MyVideosScreen extends StatelessWidget {
  final String userName;

  const MyVideosScreen({super.key, this.userName = ''});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MyVideosProvider()..loadInitial(),
      child: _MyVideosScreenContent(userName: userName),
    );
  }
}

class _MyVideosScreenContent extends StatefulWidget {
  final String userName;

  const _MyVideosScreenContent({required this.userName});

  @override
  State<_MyVideosScreenContent> createState() => _MyVideosScreenContentState();
}

class _MyVideosScreenContentState extends State<_MyVideosScreenContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    // Trigger infinite scroll when within 250px of the bottom
    if (currentScroll >= maxScroll - 250) {
      context.read<MyVideosProvider>().loadMore();
    }
  }

  Future<void> _handleDelete(MyVideosProvider provider) async {
    if (provider.selectedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No has seleccionado ningún video para eliminar.'),
          backgroundColor: Color(0xFF1E1E1E),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF4EFE6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Eliminar videos',
          style: TextStyle(
            color: Color(0xFF1E1E1E),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          '¿Estás seguro de que deseas eliminar ${provider.selectedCount} video(s)? Esta acción no se puede deshacer.',
          style: const TextStyle(color: Color(0xFF1E1E1E), fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      final count = await provider.deleteSelectedVideos();
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              count == 1
                  ? 'Video eliminado correctamente.'
                  : '$count videos eliminados correctamente.',
            ),
            backgroundColor: const Color(0xFF1E1E1E),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyVideosProvider>();

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF4EFE6),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: const Color(0xFF1E1E1E),
          backgroundColor: const Color(0xFFF4EFE6),
          onRefresh: provider.loadInitial,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header del canal
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: const Color(0xFFD9D2C5),
                        child: Text(
                          widget.userName.isNotEmpty
                              ? widget.userName[0].toUpperCase()
                              : 'C',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1E1E),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.userName.isNotEmpty
                                  ? widget.userName
                                  : 'Mi canal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E1E1E),
                                letterSpacing: -0.4,
                              ),
                            ),
                            const Text(
                              'Panel de creador',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7A746B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Botones de acción (Subir video / Borrar videos / Modo Selección)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: provider.isSelectionMode
                      ? Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: provider.clearSelection,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  side: const BorderSide(
                                      color: Color(0xFFD9D2C5)),
                                ),
                                child: const Text('Cancelar selección'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: provider.isDeleting
                                    ? null
                                    : () => _handleDelete(provider),
                                icon: provider.isDeleting
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.delete_forever_rounded,
                                        size: 18,
                                      ),
                                label: Text(
                                  provider.selectedCount > 0
                                      ? 'Eliminar (${provider.selectedCount})'
                                      : 'Eliminar',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: provider.isUploading
                                    ? null
                                    : () => UploadVideoModal.show(
                                          context,
                                          provider,
                                        ),
                                icon: provider.isUploading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.upload_rounded, size: 18),
                                label: Text(
                                  provider.isUploading
                                      ? 'Subiendo...'
                                      : 'Subir video',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1E1E1E),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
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
                                onPressed: provider.videos.isEmpty
                                    ? null
                                    : provider.toggleSelectionMode,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                ),
                                label: const Text('Borrar videos'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF1E1E1E),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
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

              // Contenido: Lista de videos o Estados de Carga/Error/Vacío
              if (provider.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF1E1E1E),
                    ),
                  ),
                )
              else if (provider.error != null && provider.videos.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildErrorView(provider),
                )
              else if (provider.videos.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyView(),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    MediaQuery.of(context).padding.bottom + 80,
                  ),
                  sliver: SliverList.builder(
                    itemCount: provider.videos.length + (provider.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == provider.videos.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.0),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF1E1E1E),
                              ),
                            ),
                          ),
                        );
                      }

                      final video = provider.videos[index];
                      final isSelected = provider.selectedVideoIds.contains(video.id);
                      final isUploadingThis = provider.isUploading &&
                          video.id == provider.temporaryVideo?.id;

                      return OwnVideoCard(
                        video: video,
                        isSelected: isSelected,
                        isSelectionMode: provider.isSelectionMode,
                        onToggleSelect: () => provider.toggleSelect(video.id),
                        isUploading: isUploadingThis,
                        uploadProgress: provider.uploadProgress,
                        uploadStatusText: provider.uploadStatusText,
                      );
                    },
                  ),
                ),
            ],
          ),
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
        onMyVideosTap: () {},
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.video_library_outlined,
              size: 64,
              color: Color(0xFF7A746B),
            ),
            const SizedBox(height: 16),
            const Text(
              'Aún no has subido ningún video',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1E1E),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tus videos aparecerán aquí una vez que los subas. Pulsa "Subir video" para comenzar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF7A746B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(MyVideosProvider provider) {
    final error = provider.error;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: Color(0xFF7A746B),
            ),
            const SizedBox(height: 16),
            Text(
              error?.title ?? 'Error al cargar tus videos',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1E1E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error?.detail ??
                  'No se pudo conectar con el servidor. Por favor verifica tu conexión.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF7A746B),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: provider.loadInitial,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
