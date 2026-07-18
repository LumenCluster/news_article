import 'dart:convert';
import 'package:http/http.dart' as http;

class BaseService {
  Future<List<T>> fetchArticles<T>({
    required String url,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((json) => fromJson(json)).toList();
      } else {
        throw Exception('Failed to load articles from $url (Status: ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
