import 'dart:convert';
import 'dart:io';
import 'dart:async';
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

    } on TimeoutException {
      throw Exception('Request timed out. Please check your internet connection.');
    } on SocketException {
      throw Exception('No internet connection. Please try again later.');
    } on FormatException {
      throw Exception('Received invalid JSON format.');
    } catch (e) {
      print('Unhandled error: $e');
      throw Exception('Something went wrong. Please try again.');
    }
  }

  List<Politics> _parsePoliticsResponse(String responseBody) {
    final List<dynamic> data = json.decode(responseBody);

    if (data.isEmpty) {
      throw Exception('No politics articles found in the response.');
    }

    return data.map((json) => Politics.fromJson(json)).toList();
  }

  Exception _handleErrorResponse(http.Response response) {
    print('Politics API Error: ${response.statusCode} - ${response.body}');
    switch (response.statusCode) {
      case 400:
        return Exception('Bad request - invalid parameters.');
      case 401:
        return Exception('Unauthorized - check your API credentials.');
      case 403:
        return Exception('Forbidden - access denied.');
      case 404:
        return Exception('Politics articles not found.');
      case 500:
        return Exception('Server error - please try again later.');
      default:
        return Exception('Unexpected error: ${response.statusCode}');
    }
  }
}
