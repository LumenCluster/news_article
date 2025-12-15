// main.dart
import 'dart:convert';
import 'package:article_news/screen/notification.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// PROVIDERS
import 'provider/bookmark_provider.dart';
import 'provider/TextSizeProvider.dart';
import 'provider/ThemeProvider.dart';

// SCREENS
import 'screen/spash.dart';
import 'screen/home/HomeScreen.dart';
import 'screen/home/HomeWebScreen.dart';
import 'screen/contactUSPage.dart';
import 'screen/privacy.dart';
import 'screen/CopyrightScreen.dart';
import 'screen/bookmark.dart';
import 'screen/DownloadScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Details
import 'screen/detail/detailScreen.dart';
import 'screen/detail/detailWebScreen.dart';

// Travel / World / Tech / etc
import 'screen/world/TrendingScreen.dart';
import 'screen/world/TrendingWebScreen.dart';
import 'screen/travel/TravelScreen.dart';
import 'screen/travel/travelWebScreen.dart';
import 'screen/entertainment/entertainmentScreen.dart';
import 'screen/entertainment/enterWebScreen.dart';
import 'screen/sportsWebScreen/sportsScreen.dart';
import 'screen/sportsWebScreen/sportsWebScreen.dart';
import 'screen/econonmy/EconomyScreen.dart';
import 'screen/econonmy/EconomyWebScreen.dart';
import 'screen/technology/technologyScreen.dart';
import 'screen/technology/technologyWebScreen.dart';
import 'screen/English/englishScreen.dart';
import 'screen/English/EnglishWebScreen.dart';
import 'screen/politicsScreen.dart';
import 'politicsWebScreen.dart';

// Custom Layout
import 'ResponsiveLayout.dart';

// NOTIFICATIONS
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// ⭐ NEW IMPORTS (for unique userId)
import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:io' show Platform; // add this near other imports

// GLOBALS
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

const String kAndroidChannelId = 'my_channel';
const String kAndroidChannelName = 'App Notifications';
const String kAndroidChannelDescription = 'Used for article notifications';

final AndroidNotificationChannel androidNotificationChannel =
    AndroidNotificationChannel(
      kAndroidChannelId,
      kAndroidChannelName,
      description: kAndroidChannelDescription,
      importance: Importance.max,
    );

// --------------------------------------------------------------
//  NEW: Function to get unique device ID
// --------------------------------------------------------------
// Future<String> getUniqueDeviceId() async {
//   final deviceInfo = DeviceInfoPlugin();
//   final android = await deviceInfo.androidInfo;
//   return android.id; // unique per device
// }
Future<String> getUniqueDeviceId() async {
  final deviceInfo = DeviceInfoPlugin();

  try {
    if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;
      return android.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    } else if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;
      // identifierForVendor is the best stable id available on iOS
      return ios.identifierForVendor ??
          DateTime.now().millisecondsSinceEpoch.toString();
    } else {
      return DateTime.now().millisecondsSinceEpoch.toString();
    }
  } catch (e) {
    print("❌ getUniqueDeviceId error: $e");
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}

Future<void> registerTokenToBackend(String userId, String fcmToken) async {
  final url = Uri.parse(
    "https://news-backend-88pj.onrender.com/registerDeviceToken",
  );

  try {
    final body = jsonEncode({
      "userId": userId.toString(), // ensure userId is ALWAYS a String
      "token": fcmToken.toString(), // ensure token is ALWAYS a String
    });

    print("📤 Sending request body: $body");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: body,
    );

    print("🔥 Backend Response = ${response.statusCode} | ${response.body}");
  } catch (e) {
    print("❌ Token Registration Error = $e");
  }
}

Future<String> getOrCreateUserId() async {
  final prefs = await SharedPreferences.getInstance();

  // Check if already exists
  String? userId = prefs.getString("userId");

  // If not, generate a new one
  if (userId == null) {
    userId = DateTime.now().millisecondsSinceEpoch.toString();
    await prefs.setString("userId", userId);
    print("🆕 Created NEW userId = $userId");
  } else {
    print("🔁 Existing userId = $userId");
  }

  return userId;
}

// --------------------------------------------------------
// BACKGROUND HANDLER
// --------------------------------------------------------
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  print("🔥 Firebase initialized in main.dart"); // <- This will show

  final FlutterLocalNotificationsPlugin bgFlutterLocalNotifications =
      FlutterLocalNotificationsPlugin();

  const InitializationSettings initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  );

  await bgFlutterLocalNotifications.initialize(initSettings);

  await bgFlutterLocalNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(androidNotificationChannel);

  String title =
      message.notification?.title ?? message.data['title'] ?? 'New Article';
  String body = message.notification?.body ?? message.data['body'] ?? '';

  final androidDetails = AndroidNotificationDetails(
    androidNotificationChannel.id,
    androidNotificationChannel.name,
    channelDescription: androidNotificationChannel.description,
    importance: Importance.max,
    priority: Priority.high,
  );

  final payload = json.encode(message.data);

  await bgFlutterLocalNotifications.show(
    message.hashCode,
    title,
    body,
    NotificationDetails(android: androidDetails),
    payload: payload,
  );
}

// --------------------------------------------------
// NAVIGATE TO DETAIL
// --------------------------------------------------
void _navigateToArticleDetailFromData(Map<String, dynamic> data) {
  final String? articleIdStr = data['articleId']?.toString();
  if (articleIdStr != null) {
    final int? id = int.tryParse(articleIdStr);
    if (id != null) {
      navigatorKey.currentState?.pushNamed('/detail', arguments: id);
    }
  }
}

void _navigateToArticleDetail(RemoteMessage message) {
  _navigateToArticleDetailFromData(Map<String, dynamic>.from(message.data));
}

// --------------------------------------------------
// LOCAL NOTIFICATION TAP
// --------------------------------------------------
@pragma('vm:entry-point')
void _onDidReceiveLocalNotificationResponse(NotificationResponse response) {
  if (response.payload != null) {
    final Map<String, dynamic> data =
        json.decode(response.payload!) as Map<String, dynamic>;
    _navigateToArticleDetailFromData(data);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

  const InitializationSettings initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  );

  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: _onDidReceiveLocalNotificationResponse,
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(androidNotificationChannel);

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // --------------------------
  // 🔵 Request permissions (iOS only)
  // --------------------------
  //await messaging.requestPermission();

  if (Platform.isIOS) {
    await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    print("🍎 iOS permissions granted");
  }
  final settings = await messaging.requestPermission();
  print(
    "🔐 iOS Permission Status: "
    "alert=${settings.alert}, "
    "badge=${settings.badge}, "
    "sound=${settings.sound}, "
    "authorizationStatus=${settings.authorizationStatus}",
  );
  DarwinInitializationSettings(
    requestSoundPermission: true,
    requestBadgePermission: true,
    requestAlertPermission: true,
  );

  // --------------------------
  // 📱 Device ID (unique)
  // --------------------------
  final deviceId = await getUniqueDeviceId();

  // --------------------------
  // 🔥 Get FCM Token
  // --------------------------
  // final fcmToken = await messaging.getToken();
  // print("🔥 FCM TOKEN = $fcmToken");

  // declare here so it's available everywhere in the method
  String? fcmToken;

  //final messaging = FirebaseMessaging.instance;

  if (Platform.isIOS) {
    final apnsToken = await messaging.getAPNSToken();

    if (apnsToken != null) {
      fcmToken = await messaging.getToken();
      print("🔥 FCM TOKEN = $fcmToken");
    } else {
      print("⚠️ APNS TOKEN IS NULL — iOS will NOT receive push notifications!");
    }
  } else {
    fcmToken = await messaging.getToken();
    print("🔥 FCM TOKEN = $fcmToken");
  }

  // ✅ now safe to use
  if (fcmToken != null) {
    registerTokenToBackend(deviceId, fcmToken!);
  }

  // --------------------------
  // 🍎 Get APNs Token (iOS only)
  // --------------------------
  String? apnsToken;
  if (Platform.isIOS) {
    apnsToken = await FirebaseMessaging.instance.getAPNSToken();
    print("🍎 APNS TOKEN = $apnsToken");
  }

  // --------------------------
  // 📡 Register both tokens to backend (if available)
  // --------------------------
  if (fcmToken != null) {
    registerTokenToBackend(deviceId, fcmToken);
  }

  if (apnsToken != null) {
    // Only if backend also expects APNs tokens
    registerTokenToBackend(deviceId, apnsToken);
  }

  // --------------------------
  // 🔄 Handle FCM token refresh
  // --------------------------
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    final id = await getUniqueDeviceId();
    print("♻️ Token refreshed = $newToken");
    registerTokenToBackend(id, newToken);
  });

  // --------------------------
  // 📌 App launched by tapping notification (terminated state)
  // --------------------------
  final RemoteMessage? initialMessage =
      await FirebaseMessaging.instance.getInitialMessage();

  if (initialMessage != null) {
    Future.delayed(const Duration(milliseconds: 500), () {
      _navigateToArticleDetail(initialMessage);
    });
  }

  // --------------------------
  // 📌 Notification opened from background
  // --------------------------
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    _navigateToArticleDetail(message);
  });

  // --------------------------
  // 🔔 FOREGROUND notification
  // --------------------------
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final String title =
        message.notification?.title ?? message.data['title'] ?? 'New Article';
    final String body =
        message.notification?.body ?? message.data['body'] ?? '';

    flutterLocalNotificationsPlugin.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          androidNotificationChannel.id,
          androidNotificationChannel.name,
          channelDescription: androidNotificationChannel.description,
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      payload: json.encode(message.data),
    );

    print("📬 Foreground Notification Received!");
    print("🔔 Title: ${message.notification?.title}");
    print("📝 Body: ${message.notification?.body}");
    print("📦 Data: ${message.data}");
  });

  // --------------------------
  // ▶️ Start App
  // --------------------------
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ChangeNotifierProvider(create: (_) => TextSizeProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer2<TextSizeProvider, ThemeProvider>(
        builder: (context, textSizeProvider, themeProvider, child) {
          final textSize = textSizeProvider.textSize;
          final dynamicTextTheme = TextTheme(
            bodyLarge: TextStyle(fontSize: textSize + 2),
            bodyMedium: TextStyle(fontSize: textSize),
            bodySmall: TextStyle(fontSize: textSize - 2),
            titleLarge: TextStyle(fontSize: textSize + 4),
            titleMedium: TextStyle(fontSize: textSize + 2),
          );
          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: Colors.white,
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                elevation: 0,
              ),
              textTheme: dynamicTextTheme.apply(
                bodyColor: Colors.black,
                displayColor: Colors.black,
              ),
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF121216),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF121216),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              textTheme: dynamicTextTheme.apply(
                bodyColor: Colors.white,
                displayColor: Colors.white,
              ),
            ),
            initialRoute: '/',
            routes: {
              '/': (_) => SplashScreen(),
              '/home':
                  (_) => ResponsiveLayout(
                    mobileBody: HomeScreen(),
                    tabletBody: HomeWebScreen(),
                    desktopBody: HomeWebScreen(),
                  ),
              '/contact': (_) => ContactUsPage(),
              '/privacy': (_) => PrivacyScreen(),
              '/copyright': (_) => CopyrightScreen(),
            },
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/detail':
                  final articleId = settings.arguments as int;
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: DetailTechPage(articleId: articleId),
                          tabletBody: DetailWebTechPage(articleId: articleId),
                          desktopBody: DetailWebTechPage(articleId: articleId),
                        ),
                  );
                case '/world':
                case '/trending':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: TrendingScreen(),
                          tabletBody: WorldScreen(),
                          desktopBody: WorldScreen(),
                        ),
                  );
                case '/saved':
                  return MaterialPageRoute(builder: (_) => BookmarkPage());
                case '/downloads':
                  return MaterialPageRoute(builder: (_) => DownloadScreen());
                case '/sports':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: SportsScreen(),
                          tabletBody: SportsWebScreen(),
                          desktopBody: SportsWebScreen(),
                        ),
                  );
                case '/politics':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: PoliticsScreen(),
                          tabletBody: PoliticsWebScreen(),
                          desktopBody: PoliticsWebScreen(),
                        ),
                  );
                case '/entertainment':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: EntertainmentScreen(),
                          tabletBody: EntertainmentWebScreen(),
                          desktopBody: EntertainmentWebScreen(),
                        ),
                  );
                case '/economy':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: EconomyScreen(),
                          tabletBody: EconomyWebScreen(),
                          desktopBody: EconomyWebScreen(),
                        ),
                  );
                case '/science':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: TechnologyScreen(),
                          tabletBody: TechnologyWebScreen(),
                          desktopBody: TechnologyWebScreen(),
                        ),
                  );
                case '/travel':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: TravelScreen(),
                          tabletBody: TravelWebScreen(),
                          desktopBody: TravelWebScreen(),
                        ),
                  );
                case '/english':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: EnglishScreen(),
                          tabletBody: EnglishWebScreen(),
                          desktopBody: EnglishWebScreen(),
                        ),
                  );
                default:
                  return MaterialPageRoute(
                    builder:
                        (_) => Scaffold(
                          body: Center(child: Text("Page not found")),
                        ),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
