import '../model/trending.dart';
import '../service/trending_news_service.dart';

class TrendingNewsRepository {
  final TrendingNewsService _service = TrendingNewsService();

  Future<List<Trending>> getTrendingNews() {
    return _service.fetchTrendingNews();
  }
}
