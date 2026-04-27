import '../models/Notification.dart';
import '../serices/notification/NotificationService.dart';

class NotificationRepository {
  final NotificationService _fashionService = NotificationService();

  Future<List<NotificationModel>> getNotificationArticles() async {
    try {
      return await _fashionService.fetchNotificationArticles();
    } catch (e) {
      throw Exception('Error fetching fashion articles: $e');
    }
  }
}