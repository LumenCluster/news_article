import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/latest.dart';

class LatestService {
  final String baseUrl = 'https://news-backend-88pj.onrender.com/articles/latest';

  Future<List<Latest>> fetchLatest() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      // ✅ Decode bodyBytes using UTF-8 to fix special characters
      List<dynamic> jsonList = json.decode(utf8.decode(response.bodyBytes));
      return jsonList.map((json) => Latest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load latest items');
    }
  }
}
