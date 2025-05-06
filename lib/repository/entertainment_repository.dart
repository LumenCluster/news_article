import '../model/entertainment.dart';
import '../service/entertainment_service.dart';

class EntertainmentRepository {
  final EntertainmentService _service = EntertainmentService();

  Future<List<Entertainment>> getEntertainment() {
    return _service.fetchEntertainment();
  }
}
