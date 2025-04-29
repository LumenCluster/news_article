import '../model/technology.dart';
import '../service/TechnologyService.dart';

class TechnologyRepository {
  final TechnologyService _service = TechnologyService();

  // Fetch all technologies
  Future<List<Technology>> getTechnologies() {
    return _service.fetchTechnologies();
  }

  // Fetch a single technology by ID
  Future<Technology> getTechnologyById(int id) {
    return _service.fetchTechnologyById(id);
  }
}

