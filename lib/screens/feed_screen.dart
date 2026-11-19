import 'dart:async';

import 'package:flutter/material.dart';
import '../models/result_page.dart';
import '../models/video_summary.dart';
import '../repositories/video_repository.dart';
import '../services/api_exception.dart';
import '../utils/format.dart';
import '../widgets/video_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../services/cognito_auth.dart';
import 'account_screen.dart';
import 'cognito_account_screen.dart';
import 'my_videos_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key, this.userName = ''});

  final String userName;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _repo = VideoRepository.instance;

  // orden
  FeedSort _sort = FeedSort.recent;

  // lista
  final List<VideoSummary> _videos = [];
  String? _cursor;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  // evita respuestas viejas
  int _request = 0;

  // busqueda
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';

  // buscando o feed
  bool get _searching => _query.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // pedir pagina
  Future<ResultPage<VideoSummary>> _fetch({String? cursor}) {
    if (_searching) return _repo.search(_query, cursor: cursor);
    return _repo.feed(sort: _sort, cursor: cursor);
  }

  // escribir en la barra
  void _onSearchChanged(String text) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _applySearch(text),
    );
  }

  // buscar ya
  void _applySearch(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (query == _query) return;
    setState(() => _query = query);
    _load();
  }

  // limpiar busqueda
  void _clearSearch() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _applySearch('');
  }

  // primera pagina
  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _fetch();
      if (!mounted || request != _request) return;
      setState(() {
        _videos
          ..clear()
          ..addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  // siguiente pagina
  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    final request = _request;
    setState(() => _loadingMore = true);
    try {
      final page = await _fetch(cursor: _cursor);
      if (!mounted || request != _request) return;
      setState(() {
        _videos.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  // cambiar orden
  void _changeSort(FeedSort sort) {
    if (sort == _sort) return;
    setState(() => _sort = sort);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // deja que la lista pase por debajo de la hudbar para que se vea el desenfoque
      extendBody: true,
      backgroundColor: Color(0xFFF4EFE6),

      //cuerpo
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          // jalar para recargar
          onRefresh: _load,
          child: NotificationListener<ScrollNotification>(
            // cargar mas al llegar abajo
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 400) _loadMore();
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: TextField(
                      controller: _searchController,
                      maxLength: 200,
                      textInputAction: TextInputAction.search,
                      onChanged: _onSearchChanged,
                      onSubmitted: _applySearch,
                      style: const TextStyle(color: Color(0xFF1E1E1E)),
                      decoration: InputDecoration(
                        hintText: 'Buscar en MyCilinder',
                        hintStyle: const TextStyle(color: Color(0xFF7A746B)),
                        counterText: '',
                        prefixIcon: const Icon(Icons.search,
                            color: Color(0xFF7A746B)),

                        // boton limpiar
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close_rounded,
                                    color: Color(0xFF7A746B)),
                                tooltip: 'Limpiar',
                              ),
                        filled: true,
                        fillColor: Color(0xFFEAE4D9),
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 11),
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
                  ),
                ),

                // chips de orden o titulo de busqueda
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: _searching
                        ? Text(
                            'Resultados para "$_query"',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E1E1E),
                            ),
                          )
                        : Row(
                            children: [
                              for (final sort in FeedSort.values) ...[
                                _SortChip(
                                  label: sort.label,
                                  selected: sort == _sort,
                                  onTap: () => _changeSort(sort),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                  ),
                ),

                // cargando
                if (_loading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )

                // error
                else if (_error != null)
                  SliverToBoxAdapter(
                    child: _FeedMessage(
                      icon: Icons.cloud_off_rounded,
                      text: _error!,
                      action: 'Reintentar',
                      onAction: _load,
                    ),
                  )

                // vacio
                else if (_videos.isEmpty)
                  SliverToBoxAdapter(
                    child: _searching
                        ? _FeedMessage(
                            icon: Icons.search_off_rounded,
                            text: 'Sin resultados para "$_query".',
                            action: 'Ver todos los videos',
                            onAction: _clearSearch,
                          )
                        : const _FeedMessage(
                            icon: Icons.video_library_outlined,
                            text: 'Todavía no hay videos.',
                          ),
                  )

                // lista de videos
                else
                  SliverPadding(
                    // abajo: alto de la hudbar + 12, para que el último video no quede tapado
                    padding: EdgeInsets.fromLTRB(
                        16, 0, 16, MediaQuery.of(context).padding.bottom + 12),
                    sliver: SliverList.builder(
                      itemCount: _videos.length + (_hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        // cargando mas
                        if (index == _videos.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final video = _videos[index];
                        return VideoCard(
                          videoId: video.id,
                          thumbnailUrl: video.thumbnailUrl,
                          title: video.title,
                          channelName: video.creatorName,
                          views: viewsLabel(video.viewCount),
                          timeAgo: timeAgo(video.publishedAt),
                          durationSeconds: video.durationSeconds,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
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
              builder: (_) => MyVideosScreen(userName: widget.userName),
            ),
          );
        },
      ),
    );
  }
}

// chip de orden
class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          // seleccionado blanco
          color: selected ? Colors.white : const Color(0xFFEAE4D9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.white : const Color(0xFFD9D2C5),
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: selected
                ? const Color(0xFF1E1E1E)
                : const Color(0xFF7A746B),
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// mensaje de estado
class _FeedMessage extends StatelessWidget {
  const _FeedMessage({
    required this.icon,
    required this.text,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      child: Column(
        children: [
          Icon(icon, size: 40, color: const Color(0xFF7A746B)),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF7A746B)),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}
