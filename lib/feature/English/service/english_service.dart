import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../data/models/english.dart';

class EnglishService {
  static const String _englishApiUrl = 'https://news-backend-88pj.onrender.com/English/articles';

  Future<List<English>> fetchEnglishArticles() async {
    final response = await http.get(Uri.parse(_englishApiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((json) => English.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load English articles');
    }
  }
}
