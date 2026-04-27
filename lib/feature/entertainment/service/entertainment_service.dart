import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../data/models/Entertainment.dart';

class EntertainmentService {
  final String _entertainmentApiUrl = 'https://news-backend-88pj.onrender.com/Entertainment/articles';

  Future<List<Entertainment>> fetchEntertainment() async {
    final response = await http.get(Uri.parse(_entertainmentApiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((json) => Entertainment.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load entertainment articles');
    }
  }
}
