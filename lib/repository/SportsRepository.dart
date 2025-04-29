import '../model/SportsModel.dart';
import '../service/sports_service.dart';

class SportsRepository {
  final SportsService _service = SportsService();

  Future<List<Sports>> getSports() {
    return _service.fetchSports();
  }
}
