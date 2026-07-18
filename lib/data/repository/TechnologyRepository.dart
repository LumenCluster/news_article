import '../models/technology.dart';
import 'base_repository.dart';

class TechnologyRepository {
  final BaseRepository _baseRepository = BaseRepository();

  Future<List<Technology>> getTechnologies() async {
    return await _baseRepository.getArticles<Technology>(
      url: 'https://news-backend-88pj.onrender.com/Technology/articles',
      categoryKey: 'TECHNOLOGY',
      fromJson: Technology.fromJson,
    );
  }
}
