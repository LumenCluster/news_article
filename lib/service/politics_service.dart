import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../model/politics.dart';

class PoliticsService {
  /// Your Render endpoint
  static const _url =
      'https://news-backend-88pj.onrender.com/Politics/articles';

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

          // 1️⃣  Server answered – was it real JSON?
          if (response.statusCode == 200) {
            // Render sometimes answers "OK" while booting ‑ handle that:
            if (response.body.trim().toUpperCase() == 'OK') {
              // Wait a second and try again
              await Future.delayed(const Duration(seconds: 2));
              continue;
            }

            final List list = jsonDecode(response.body) as List;
            return list.map((e) => Politics.fromJson(e)).toList();
          } else {
            // Non‑200 → no point retrying
            throw HttpException(
                'Unexpected status ${response.statusCode}: ${response.reasonPhrase}');
          }
        } on TimeoutException /* network is still waking up */ {
          if (attempt == _maxRetries) rethrow; // bubble up on last try
        } on SocketException /* no connection / dns */ {
          if (attempt == _maxRetries) rethrow;
        }
      }

      // We only reach this line if all retries failed
      throw Exception('Unable to fetch Politics articles after $attempt attempts');
    } finally {
      client.close(); // always close the client
    }
  }
}
