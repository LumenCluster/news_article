import '../model/politics.dart';
import '../service/politics_service.dart';

class PoliticsRepository {
  final PoliticsService _service = PoliticsService();

  Future<List<Politics>> getPolitics() {
    return _service.fetchPoliticsArticles();
  }
}

