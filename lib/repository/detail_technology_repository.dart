import 'package:article_news/service/detail_technology_service.dart';

import '../model/detail_technology.dart';

class DetailTechnologyRepository {
  final DetailTechnologyService _service = DetailTechnologyService();

  // Fetch all articles (if needed)
  Future<List<DetailTech>> getTechnologies() {
    return _service.fetchTechnologies(); // Ensure your service returns List<DetailTech>
  }

  // Fetch a single article by ID
  Future<DetailTech> getTechnologyById(int id) {
    return _service.fetchTechnologyById(id); // Should return Future<DetailTech>
  }
}
