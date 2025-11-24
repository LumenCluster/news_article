import '../model/politics.dart';
import '../service/NotifyService.dart';
import '../service/politics_service.dart';

class PoliticsRepository {
  final PoliticsService _service = PoliticsService();

  Future<List<Politics>> getPolitics() async {
    try {
      // 1. Fetch data
      final List<Politics> articles = await _service.fetchPoliticsArticles();

      // 2. Trigger NEW article notification
      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        await NotifyService.checkAndShowNotification(
          category: "POLITICS",
          articleId: latestArticle.id,               // ✅ Required for new-article detection
          title: latestArticle.title,
          body: "New political update available",
        );
      }

      return articles;
    } catch (e) {
      throw Exception('Error fetching politics articles: $e');
    }
  }
}
