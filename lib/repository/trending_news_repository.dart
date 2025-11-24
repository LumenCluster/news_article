import '../model/trending.dart';
import '../service/NotifyService.dart';
import '../service/trending_news_service.dart';

class TrendingNewsRepository {
  final TrendingNewsService _service = TrendingNewsService();

  Future<List<Trending>> getTrendingNews() async {
    try {
      // 1. Fetch the data
      final List<Trending> articles = await _service.fetchTrendingNews();

      // 2. Trigger NEW article notification
      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        await NotifyService.checkAndShowNotification(
          category: "WORLD",                         // ✅ Use the category that matches user settings
          articleId: latestArticle.id,               // ✅ Required for new-article detection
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
