import '../../feature/entertainment/service/entertainment_service.dart';
import '../models/Entertainment.dart';
import '../serices/notification/NotifyService.dart';

class EntertainmentRepository {
  final EntertainmentService _service = EntertainmentService();

  Future<List<Entertainment>> getEntertainment() async {
    // 1. Fetch data
    final List<Entertainment> articles = await _service.fetchEntertainment();

    // 2. If articles exist, check for NEW article
    if (articles.isNotEmpty) {
      final latestArticle = articles.first;

      await NotifyService.checkAndShowNotification(
        category: "ENTERTAINMENT",
        articleId: latestArticle.id,                   // ✅ REQUIRED
        title: latestArticle.title,
        body: "New Entertainment article available!",
      );
    }

    return articles;
  }
}
