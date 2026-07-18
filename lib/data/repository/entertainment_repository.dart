import '../models/Entertainment.dart';
import 'base_repository.dart';

class EntertainmentRepository {
  final BaseRepository _baseRepository = BaseRepository();

  Future<List<Entertainment>> getEntertainment() async {
    return await _baseRepository.getArticles<Entertainment>(
      url: 'https://news-backend-88pj.onrender.com/Entertainment/articles',
      categoryKey: 'ENTERTAINMENT',
      fromJson: Entertainment.fromJson,
    );
  }
}
