import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../data/models/trending.dart';

class TrendingNewsService {
  final String _baseUrl = 'https://news-backend-88pj.onrender.com';

  Future<List<Trending>> fetchTrendingNews() async {
    final url = Uri.parse('$_baseUrl/articles/trending');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(utf8.decode(response.bodyBytes));
      return jsonList.map((json) => Trending.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load trending news');
    }
  }
}
