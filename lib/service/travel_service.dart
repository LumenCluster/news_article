import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/travel.dart';

class TravelService {
  static const String _travelApiUrl = 'https://news-backend-88pj.onrender.com/Travel/articles'; // Replace with the real endpoint

  Future<List<Travel>> fetchTravelArticles() async {
    final response = await http.get(Uri.parse(_travelApiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Travel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load travel articles');
    }
  }
}
