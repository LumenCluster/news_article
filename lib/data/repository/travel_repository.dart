import '../../feature/travel/service/travel_service.dart';
import '../models/travel.dart';
import '../serices/notification/NotifyService.dart';

class TravelRepository {
  final TravelService _service = TravelService();

  Future<List<Travel>> getTravelArticles() async {
    try {
      // 1. Fetch the data
      final List<Travel> articles = await _service.fetchTravelArticles();

      // 2. Trigger NEW article notification
      if (articles.isNotEmpty) {
        final latestArticle = articles.first;

        await NotifyService.checkAndShowNotification(
          category: "WORLD",                         //  Can use "TRAVEL" if that matches settings
          articleId: latestArticle.id,               //  Required for new-article detection
          title: latestArticle.title,
          body: "A new travel article is available",
        );
      }

      return articles;
    } catch (e) {
      throw Exception('Error fetching travel articles: $e');
    }
  }
}
