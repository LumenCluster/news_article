import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/politics.dart';

class PoliticsService {
  static const String _baseUrl = 'https://news-backend-88pj.onrender.com';
  static const String _politicsEndpoint = '/Politics/articles';
  static const Duration _timeoutDuration = Duration(seconds: 15);

  Future<List<Politics>> fetchPolitics() async {
    try {
      final uri = Uri.parse('$_baseUrl$_politicsEndpoint');
      final response = await http.get(uri).timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        return _parsePoliticsResponse(response.body);
      } else {
        throw _handleErrorResponse(response);
      }
    } catch (e) {
      print('Error fetching politics articles: $e');
      rethrow;
    }
  }

  List<Politics> _parsePoliticsResponse(String responseBody) {
    try {
      final List<dynamic> data = json.decode(responseBody);
      if (data.isEmpty) {
        throw Exception('No politics articles found in response');
      }
      return data.map((json) => Politics.fromJson(json)).toList();
    } on FormatException {
      throw Exception('Invalid JSON format in politics response');
    } catch (e) {
      throw Exception('Failed to parse politics articles: $e');
    }
  }

  Exception _handleErrorResponse(http.Response response) {
    print('Politics API Error: ${response.statusCode} - ${response.body}');
    switch (response.statusCode) {
      case 400:
        return Exception('Bad request - invalid parameters');
      case 401:
        return Exception('Unauthorized - check your API credentials');
      case 403:
        return Exception('Forbidden - insufficient permissions');
      case 404:
        return Exception('Politics articles not found');
      case 500:
        return Exception('Server error - please try again later');
      default:
        return Exception('Failed to load politics news: ${response.statusCode}');
    }
  }

}

