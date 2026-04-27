import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../data/models/detail_technology.dart';

class DetailTechnologyService {
  final String baseUrl = "https://news-backend-88pj.onrender.com/articles";

  // ✅ Decode response using UTF-8 to fix misencoded characters
  Future<List<DetailTech>> fetchTechnologies() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((jsonItem) => DetailTech.fromJson(jsonItem)).toList();
    } else {
      throw Exception('Failed to load articles');
    }
  }

  // ✅ Proper UTF-8 decoding for a single article
  Future<DetailTech> fetchTechnologyById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      final jsonData = json.decode(utf8.decode(response.bodyBytes));
      return DetailTech.fromJson(jsonData);
    } else {
      throw Exception('Failed to load article with ID $id');
    }
  }
}
