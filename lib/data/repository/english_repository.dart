import '../../feature/English/service/english_service.dart';
import '../models/english.dart';
import '../serices/notification/NotifyService.dart';

class EnglishRepository {
  final EnglishService _service = EnglishService();

  Future<List<English>> getEnglishArticles() async {
    try {
      // 1. Fetch English Articles
      final List<English> articles = await _service.fetchEnglishArticles();

      // 2. New-Article Notification Logic
      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        await NotifyService.checkAndShowNotification(
          category: "LITERATURE",
          articleId: latestArticle.id,
          title: latestArticle.title,
          body: "New article available now",
        );
      }

      return articles;
    } catch (e) {
      throw Exception('Error fetching English articles: $e');
    }
  }
}
