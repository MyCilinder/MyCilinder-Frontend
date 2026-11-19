import '../models/result_page.dart';
import '../models/video_summary.dart';
import '../services/api_client.dart';
import '../services/api_config.dart';

// orden del feed
enum FeedSort {
  recent('recent', 'Recientes'),
  mostViewed('most_viewed', 'Más vistos');

  const FeedSort(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

// videos del catalogo
abstract class VideoRepository {
  // real o falso
  static VideoRepository get instance =>
      ApiConfig.fakeCatalog ? FakeVideoRepository() : ApiVideoRepository();

  // feed con cursor
  Future<ResultPage<VideoSummary>> feed({
    FeedSort sort = FeedSort.recent,
    String? cursor,
  });

  // buscar con cursor
  Future<ResultPage<VideoSummary>> search(String query, {String? cursor});
}

// contra el backend
class ApiVideoRepository implements VideoRepository {
  ApiVideoRepository({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  @override
  Future<ResultPage<VideoSummary>> feed({
    FeedSort sort = FeedSort.recent,
    String? cursor,
  }) async {
    final json = await _api.get('/feed', auth: false, query: {
      'sort': sort.apiValue,
      'limit': '20',
      'cursor': ?cursor,
    }) as Map<String, dynamic>;
    return ResultPage.fromJson(json, VideoSummary.fromJson);
  }

  @override
  Future<ResultPage<VideoSummary>> search(String query,
      {String? cursor}) async {
    final json = await _api.get('/search', auth: false, query: {
      'q': query,
      'limit': '20',
      'cursor': ?cursor,
    }) as Map<String, dynamic>;
    return ResultPage.fromJson(json, VideoSummary.fromJson);
  }
}

// datos falsos
class FakeVideoRepository implements VideoRepository {
  static const _pageSize = 8;

  // videos de ejemplo
  static final List<VideoSummary> _videos = () {
    const titles = [
      'Viajando por Andorra',
      'Contenido Slow-Living',
      'Amanecer en las montañas',
      'Cómo preparar el café perfecto',
      'Una noche en la ciudad',
      'Recorrido por el campus del ITESO',
      'Receta de tacos al pastor',
      'Tutorial de Flutter desde cero',
      'Vlog del fin de semana',
      'Paisajes de Oaxaca',
      'Guitarra para principiantes',
      'Mi rutina de mañana',
      'Probando comida callejera',
      'Atardecer en la playa',
      'Cómo organizar tu escritorio',
      'Lluvia en el bosque',
      'Ruta en bici por Guadalajara',
      'Plantas para interiores',
      'Concierto en el parque',
      'Explorando un mercado local',
    ];
    const creators = [
      'Deroo Travel',
      'Jony Samher',
      'Nature Lab',
      'Morning Brew',
      'Urban Walks',
    ];
    const views = [256000, 2700, 48000, 91000, 12000, 530, 8400, 1200000];
    final now = DateTime.now();

    return [
      for (var i = 0; i < titles.length; i++)
        VideoSummary(
          id: 'fake-$i',
          title: titles[i],
          thumbnailUrl: 'https://picsum.photos/seed/feed$i/640/360',
          creatorId: 'creator-${i % creators.length}',
          creatorName: creators[i % creators.length],
          durationSeconds: 45 + i * 37,
          viewCount: views[i % views.length],
          publishedAt: now.subtract(Duration(hours: 2 + i * 9)),
        ),
    ];
  }();

  @override
  Future<ResultPage<VideoSummary>> feed({
    FeedSort sort = FeedSort.recent,
    String? cursor,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // ordenar
    final sorted = [..._videos];
    if (sort == FeedSort.mostViewed) {
      sorted.sort((a, b) => b.viewCount.compareTo(a.viewCount));
    } else {
      sorted.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    }

    return _page(sorted, cursor);
  }

  @override
  Future<ResultPage<VideoSummary>> search(String query,
      {String? cursor}) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // todas las palabras en el titulo
    final words = _plain(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final found = _videos.where((v) {
      final title = _plain(v.title);
      return words.every(title.contains);
    }).toList();

    return _page(found, cursor);
  }

  // cursor es el indice
  ResultPage<VideoSummary> _page(List<VideoSummary> all, String? cursor) {
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = (start + _pageSize).clamp(0, all.length);
    return ResultPage(
      items: all.sublist(start.clamp(0, all.length), end),
      nextCursor: end < all.length ? '$end' : null,
    );
  }

  // sin acentos ni mayusculas
  String _plain(String text) {
    const from = 'áéíóúüñ';
    const to = 'aeiouun';
    var result = text.toLowerCase();
    for (var i = 0; i < from.length; i++) {
      result = result.replaceAll(from[i], to[i]);
    }
    return result;
  }
}
