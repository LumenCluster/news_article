import '../../feature/technology/service/TechnologyService.dart';
import '../models/technology.dart';
import '../serices/notification/NotifyService.dart';

class TechnologyRepository {
  final TechnologyService _service = TechnologyService();

  // Fetch all technologies
  Future<List<Technology>> getTechnologies() async {
    try {
      // 1. Fetch the data
      final List<Technology> articles = await _service.fetchTechnologies();

      // 2. Trigger NEW article notification
      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        await NotifyService.checkAndShowNotification(
          category: "TECHNOLOGY",
          articleId: latestArticle.id,              // ✅ Required for new-article detection
          title: latestArticle.title,
          body: "New technology story available",
        );
      }

      return articles;
    } catch (e) {
      throw Exception('Error fetching technology articles: $e');
    }
  }

  // Fetch a single technology by ID (no change needed here)
  Future<Technology> getTechnologyById(int id) {
    return _service.fetchTechnologyById(id);
  }
}
