import '../model/travel.dart';
import '../service/travel_service.dart';

class TravelRepository {
  final TravelService _service = TravelService();

  Future<List<Travel>> getTravelArticles() {
    return _service.fetchTravelArticles();
  }
}
