import '../models/english.dart';
import 'base_repository.dart';

class EnglishRepository {
  final BaseRepository _baseRepository = BaseRepository();

  Future<List<English>> getEnglishArticles() async {
    return await _baseRepository.getArticles<English>(
      url: 'https://news-backend-88pj.onrender.com/English/articles',
      categoryKey: 'LITERATURE',
      fromJson: English.fromJson,
    );
  }
}
