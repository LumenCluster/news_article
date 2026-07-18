import '../models/politics.dart';
import 'base_repository.dart';

class PoliticsRepository {
  final BaseRepository _baseRepository = BaseRepository();

  Future<List<Politics>> getPolitics() async {
    return await _baseRepository.getArticles<Politics>(
      url: 'https://news-backend-88pj.onrender.com/Politics/articles',
      categoryKey: 'POLITICS',
      fromJson: Politics.fromJson,
    );
  }
}
