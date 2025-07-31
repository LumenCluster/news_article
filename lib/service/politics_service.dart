import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../model/politics.dart';

class PoliticsService {
  /// Your Render endpoint
  static const _url = 'https://news-backend-88pj.onrender.com/Politics/articles';

  /// Give the cold‑start a bit more breathing room
  static const _timeout = Duration(seconds: 45);

  /// How many times we’ll retry before giving up
  static const _maxRetries = 3;

  Future<List<Politics>> fetchPoliticsArticles() async {
    final client = http.Client();

    try {
      int attempt = 0;
      while (attempt < _maxRetries) {
        attempt++;

        try {
          final response = await client
              .get(Uri.parse(_url), headers: {'accept': 'application/json'})
              .timeout(_timeout);

          if (response.statusCode == 200) {
            final responseBody = utf8.decode(response.bodyBytes); // ✅ UTF-8 decoding here

            if (responseBody.trim().toUpperCase() == 'OK') {
              await Future.delayed(const Duration(seconds: 2));
              continue;
            }

            final List list = jsonDecode(responseBody) as List;
            return list.map((e) => Politics.fromJson(e)).toList();
          } else {
            throw HttpException(
              'Unexpected status ${response.statusCode}: ${response.reasonPhrase}',
            );
          }
        } on TimeoutException {
          if (attempt == _maxRetries) rethrow;
        } on SocketException {
          if (attempt == _maxRetries) rethrow;
        }
      }

      throw Exception('Unable to fetch Politics articles after $attempt attempts');
    } finally {
      client.close();
    }
  }
}
