import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../data/models/SportsModel.dart';

class SportsService {
  static const String _sportsApiUrl = 'https://news-backend-88pj.onrender.com/category/Sports/articles';

  Future<List<Sports>> fetchSports() async {
    final response = await http.get(Uri.parse(_sportsApiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((json) => Sports.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load sports news');
    }
  }
}
