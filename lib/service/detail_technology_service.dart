import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/detail_technology.dart';

class DetailTechnologyService {
  final String baseUrl = "https://news-backend-88pj.onrender.com/articles";

  // Fetch all articles (optional)
  Future<List<DetailTech>> fetchTechnologies() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((jsonItem) => DetailTech.fromJson(jsonItem)).toList();
    } else {
      throw Exception('Failed to load articles');
    }
  }

  // Fetch one article by ID
  Future<DetailTech> fetchTechnologyById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return DetailTech.fromJson(jsonData);
    } else {
      throw Exception('Failed to load article with ID $id');
    }
  }
}
