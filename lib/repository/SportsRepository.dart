import '../model/SportsModel.dart';
import '../service/NotifyService.dart';
import '../service/sports_service.dart';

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
