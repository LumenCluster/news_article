import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/technology.dart';

class TechnologyService {
  static const String _apiUrl = 'https://news-backend-88pj.onrender.com/Technology/articles';  // Replace with your actual API URL

  // Fetch all technologies
  Future<List<Technology>> fetchTechnologies() async {
    final response = await http.get(Uri.parse(_apiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Technology.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load technologies');
    }
  }

  // Fetch a single technology by ID
  Future<Technology> fetchTechnologyById(int id) async {
    final response = await http.get(Uri.parse('$_apiUrl/$id'));

    if (response.statusCode == 200) {
      return Technology.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load technology');
    }
  }
}
