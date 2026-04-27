
import '../../feature/world/service/LatestService.dart';
import '../models/latest.dart';
import '../serices/notification/NotifyService.dart';

class LatestRepository {
  final LatestService _service = LatestService();

  Future<List<Latest>> getAllLatest() async {
    // Fetch data
    final List<Latest> articles = await _service.fetchLatest();

    if (articles.isNotEmpty) {
      final latestArticle = articles.first;

      await NotifyService.checkAndShowNotification(
        category: latestArticle.name,            // Example: "TECHNOLOGY"
        articleId: latestArticle.id,
        title: latestArticle.title,
        body: "New update in ${latestArticle.name}",
      );
    }

    return articles;
  }

  Future<List<Latest>> getLatestByCategory(String categoryName) async {
    final latestItems = await _service.fetchLatest();

    final filtered = latestItems
        .where((item) => item.name.toLowerCase() == categoryName.toLowerCase())
        .toList();

    if (filtered.isNotEmpty) {
      final latestArticle = filtered.first;

      await NotifyService.checkAndShowNotification(
        category: categoryName,                  // "SPORTS", "TECHNOLOGY", etc.
        articleId: latestArticle.id,             // ✅ REQUIRED
        title: latestArticle.title,
        body: "New story available",
      );
    }

    return filtered;
  }
}
