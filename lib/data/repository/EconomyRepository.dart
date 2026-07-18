import '../models/economy.dart';
import 'base_repository.dart';

class EconomyRepository {
  final BaseRepository _baseRepository = BaseRepository();

  Future<List<Economy>> getEconomyArticles() async {
    return await _baseRepository.getArticles<Economy>(
      url: 'https://news-backend-88pj.onrender.com/Economy/articles',
      categoryKey: 'ECONOMY',
      fromJson: Economy.fromJson,
    );
  }
}
