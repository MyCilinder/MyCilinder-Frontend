import '../models/result_page.dart';
import '../models/video_summary.dart';
import '../services/api_client.dart';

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
  // el del backend
  static VideoRepository get instance => ApiVideoRepository();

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
