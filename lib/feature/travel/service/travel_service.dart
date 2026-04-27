import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../data/models/travel.dart';

class TravelService {
  static const String _travelApiUrl = 'https://news-backend-88pj.onrender.com/Editorial/articles';

  Future<List<Travel>> fetchTravelArticles() async {
    final response = await http.get(Uri.parse(_travelApiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((json) => Travel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load travel articles');
    }
  }
}
