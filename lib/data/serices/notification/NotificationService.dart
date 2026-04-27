import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../models/Notification.dart';

class NotificationService {
  static const String _fashionApiUrl =
      'https://news-backend-88pj.onrender.com/notifications';

  Future<List<NotificationModel>> fetchNotificationArticles() async {
    final response = await http.get(Uri.parse(_fashionApiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
      return data.map((json) => NotificationModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load fashion articles');
    }
  }
}
