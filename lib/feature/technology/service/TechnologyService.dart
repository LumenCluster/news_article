import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../data/models/technology.dart';

class TechnologyService {
  static const String _apiUrl = 'https://news-backend-88pj.onrender.com/Technology/articles';

  Future<List<Technology>> fetchTechnologies() async {
    final response = await http.get(Uri.parse(_apiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((json) => Technology.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load technologies');
    }
  }

  Future<Technology> fetchTechnologyById(int id) async {
    final response = await http.get(Uri.parse('$_apiUrl/$id'));

    if (response.statusCode == 200) {
      return Technology.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Failed to load technology');
    }
  }
}
