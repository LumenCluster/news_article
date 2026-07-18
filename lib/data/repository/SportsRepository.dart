import '../models/SportsModel.dart';
import 'base_repository.dart';

class SportsRepository {
  final BaseRepository _baseRepository = BaseRepository();

  Future<List<Sports>> getSports() async {
    return await _baseRepository.getArticles<Sports>(
      url: 'https://news-backend-88pj.onrender.com/category/Sports/articles',
      categoryKey: 'SPORTS',
      fromJson: Sports.fromJson,
    );
  }
}
