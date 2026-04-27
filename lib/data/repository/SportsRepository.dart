import '../../feature/sports/service/sports_service.dart';
import '../models/SportsModel.dart';
import '../serices/notification/NotifyService.dart';

class SportsRepository {
  final SportsService _service = SportsService();

  Future<List<Sports>> getSports() async {
    try {
      // 1. Fetch the data
      final List<Sports> articles = await _service.fetchSports();

      // 2. Trigger NEW article notification
      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        await NotifyService.checkAndShowNotification(
          category: "SPORTS",
          articleId: latestArticle.id,             // ✅ Required for new-article detection
          title: latestArticle.title,
          body: "New sports story available",
        );
      }

      return articles;
    } catch (e) {
      throw Exception('Error fetching sports articles: $e');
    }
  }
}
