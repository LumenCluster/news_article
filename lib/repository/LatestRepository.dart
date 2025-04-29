

import '../model/latest.dart';
import '../service/LatestService.dart';

class LatestRepository {
  final LatestService _service = LatestService();

  Future<List<Latest>> getAllLatest() async {
    return await _service.fetchLatest();
  }

  Future<List<Latest>> getLatestByCategory(String categoryName) async {
    final latestItems = await _service.fetchLatest();
    return latestItems.where((item) => item.name.toLowerCase() == categoryName.toLowerCase()).toList();
  }
}
