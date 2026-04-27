import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../data/models/economy.dart';

class EconomyService {
  static const String _economyApiUrl = 'https://news-backend-88pj.onrender.com/Economy/articles';

  Future<List<Economy>> fetchEconomyArticles() async {
    final response = await http.get(Uri.parse(_economyApiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((json) => Economy.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load economy articles');
    }
  }
}
