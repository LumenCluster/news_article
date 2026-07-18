import '../models/latest.dart';
import 'base_repository.dart';

class LatestRepository {
  final BaseRepository _baseRepository = BaseRepository();

  Future<List<Latest>> getAllLatest() async {
    return await _baseRepository.getArticles<Latest>(
      url: 'https://news-backend-88pj.onrender.com/articles',
      categoryKey: 'LATEST',
      fromJson: Latest.fromJson,
    );
  }
}
