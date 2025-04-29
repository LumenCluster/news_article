import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/latest.dart';

class LatestService {
  final String baseUrl = 'https://news-backend-88pj.onrender.com/articles/latest'; // update your endpoint accordingly

  Future<List<Latest>> fetchLatest() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Latest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load latest items');
    }
  }
}
