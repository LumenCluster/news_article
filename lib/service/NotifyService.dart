import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotifyService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestSoundPermission: true,
      requestBadgePermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        print("Notification tapped: ${response.payload}");
      },
    );
  }

  static Future<void> requestPermissions() async {
    final androidImpl =
    _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();

    final iosImpl =
    _notificationsPlugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosImpl?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  static Future<void> showSimpleNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'news_channel_id',
      'News Alerts',
      channelDescription: 'General News Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformDetails =
    NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  // -----------------------------------------------------------
  // NEW: Save last seen article per category
  // -----------------------------------------------------------
  static Future<void> saveLastArticleId(
      String category, int articleId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("last_seen_$category", articleId);
  }

  // -----------------------------------------------------------
  // NEW: Check if this article is new
  // -----------------------------------------------------------
  static Future<bool> isNewArticle(String category, int articleId) async {
    final prefs = await SharedPreferences.getInstance();
    int? lastSeen = prefs.getInt("last_seen_$category");

    // No last seen saved → this is first time, treat as NOT new
    if (lastSeen == null) {
      await saveLastArticleId(category, articleId);
      return false;
    }

    // Article ID > last seen means NEW
    return articleId > lastSeen;
  }

  // -----------------------------------------------------------
  // SMART NOTIFICATION (Updated to detect NEW articles only)
  // -----------------------------------------------------------
  static Future<void> checkAndShowNotification({
    required String category,
    required int articleId,  // NEW: Pass article id
    required String title,
    required String body,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    bool isAlertsEnabled = prefs.getBool('personalizedAlerts') ?? false;
    if (!isAlertsEnabled) return;

    List<String> userInterests =
        prefs.getStringList('selectedCategories') ?? [];

    if (!userInterests.map((e) => e.toUpperCase())
        .contains(category.toUpperCase())) {
      return;
    }

    // ---- NEW ARTICLE CHECK ----
    bool isNew = await isNewArticle(category, articleId);
    if (!isNew) return;

    // Send Notification
    await showSimpleNotification(
      title: "$category Update: $title",
      body: body,
    );

    // Save last seen
    await saveLastArticleId(category, articleId);
  }
}
