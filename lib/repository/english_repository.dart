import '../model/english.dart';
import '../service/english_service.dart';

class EnglishRepository {
  final EnglishService _service = EnglishService();

  Future<List<English>> getEnglishArticles() {
    return _service.fetchEnglishArticles();
  }
}
