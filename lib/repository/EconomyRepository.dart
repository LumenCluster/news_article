// repository/economy_repository.dart

import '../model/economy.dart';
import '../service/economy_service.dart';

class EconomyRepository {
  final EconomyService _economyService = EconomyService();

  Future<List<Economy>> getEconomyArticles() async {
    try {
      return await _economyService.fetchEconomyArticles();
    } catch (e) {
      throw Exception('Error fetching economy articles: $e');
    }
  }
}
