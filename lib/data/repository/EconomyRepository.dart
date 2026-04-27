import '../../feature/econonmy/service/economy_service.dart';
import '../models/economy.dart';
import '../serices/notification/NotifyService.dart';

class EconomyRepository {
  final EconomyService _economyService = EconomyService();

  Future<List<Economy>> getEconomyArticles() async {
    try {
      final List<Economy> articles = await _economyService.fetchEconomyArticles();

      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        // Trigger NEW article notification
        await NotifyService.checkAndShowNotification(
          category: "ECONOMY",
          articleId: latestArticle.id,            // ✅ REQUIRED
          title: latestArticle.title,
          body: "New article available by ${latestArticle.author}",
        );
      }

      return articles;
    } catch (e) {
      throw Exception('Error fetching economy articles: $e');
    }
  }
}
