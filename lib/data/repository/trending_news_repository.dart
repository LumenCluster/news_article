import '../../feature/trending/service/trending_news_service.dart';
import '../models/trending.dart';
import '../serices/notification/NotifyService.dart';

class TrendingNewsRepository {
  final TrendingNewsService _service = TrendingNewsService();

  Future<List<Trending>> getTrendingNews() async {
    try {
      final List<Trending> articles = await _service.fetchTrendingNews();

      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        await NotifyService.checkAndShowNotification(
          category: "WORLD",                         //  Use the category that matches user settings
          articleId: latestArticle.id,
          title: latestArticle.title,
          body: "A new trending story is available now",
        );
      }

      return articles;
    } catch (e) {
      throw Exception('Error fetching trending news articles: $e');
    }
  }
}
