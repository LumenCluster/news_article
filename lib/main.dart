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

// Details
import 'screen/detail/detailScreen.dart';
import 'screen/detail/detailWebScreen.dart';

// World / Trending
import 'screen/world/TrendingScreen.dart';
import 'screen/world/TrendingWebScreen.dart';

// Travel
import 'screen/travel/TravelScreen.dart';
import 'screen/travel/travelWebScreen.dart';

// Entertainment
import 'screen/entertainment/entertainmentScreen.dart';
import 'screen/entertainment/enterWebScreen.dart';

// Sports
import 'screen/sportsWebScreen/sportsScreen.dart';
import 'screen/sportsWebScreen/sportsWebScreen.dart';

// Economy
import 'screen/econonmy/EconomyScreen.dart';
import 'screen/econonmy/EconomyWebScreen.dart';

// Technology
import 'screen/technology/technologyScreen.dart';
import 'screen/technology/technologyWebScreen.dart';

// English
import 'screen/English/englishScreen.dart';
import 'screen/English/EnglishWebScreen.dart';

// Politics
import 'screen/politicsScreen.dart';
import 'politicsWebScreen.dart';

// Custom Layout
import 'ResponsiveLayout.dart';

// NOTIFICATIONS
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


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


// --------------------------------------------------------
// BACKGROUND HANDLER
// --------------------------------------------------------
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print("🔥 LOG: Background handler fired!");
  print("🔥 LOG: messageId = ${message.messageId}");
  print("🔥 LOG: FULL DATA = ${json.encode(message.data)}");
  print("🔥 LOG: Notification = ${message.notification?.title} / ${message.notification?.body}");

  final FlutterLocalNotificationsPlugin bgFlutterLocalNotifications =
  FlutterLocalNotificationsPlugin();

  const InitializationSettings initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  );

  await bgFlutterLocalNotifications.initialize(initSettings);

  await bgFlutterLocalNotifications
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(androidNotificationChannel);

  String title =
      message.notification?.title ?? message.data['title'] ?? 'New Article';
  String body =
      message.notification?.body ?? message.data['body'] ?? (message.data['message'] ?? '');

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

  print("🔥 LOG: Background notification displayed");
}


// --------------------------------------------------------
// NAVIGATION HELPERS
// --------------------------------------------------------
void _navigateToArticleDetailFromData(Map<String, dynamic> data) {
  print("🔥 LOG: Navigation request with data = ${json.encode(data)}");

  final String? articleIdStr = data['articleId']?.toString();
  print("🔥 LOG: Extracted articleId = $articleIdStr");

  if (articleIdStr != null) {
    final int? id = int.tryParse(articleIdStr);
    if (id != null) {
      print("🔥 LOG: Navigating to DETAIL PAGE of article $id");
      navigatorKey.currentState?.pushNamed('/detail', arguments: id);
    } else {
      print("🔥 LOG: ERROR → Article ID is not int!");
    }
  } else {
    print("🔥 LOG: ERROR → No articleId found in data!");
  }
}

void _navigateToArticleDetail(RemoteMessage message) {
  print("🔥 LOG: Navigation triggered from message: ${json.encode(message.data)}");

  try {
    _navigateToArticleDetailFromData(Map<String, dynamic>.from(message.data));
  } catch (e) {
    print("🔥 LOG: Navigation ERROR: $e");
  }
}


// --------------------------------------------------------
// LOCAL NOTIFICATION TAP HANDLER
// --------------------------------------------------------
@pragma('vm:entry-point')
void _onDidReceiveLocalNotificationResponse(NotificationResponse response) {
  print("🔥 LOG: Local notification tapped!");
  print("🔥 LOG: Payload RAW = ${response.payload}");

  try {
    if (response.payload != null) {
      final Map<String, dynamic> data =
      json.decode(response.payload!) as Map<String, dynamic>;

      print("🔥 LOG: Parsed TAP PAYLOAD = ${json.encode(data)}");

      _navigateToArticleDetailFromData(data);
    }
  } catch (e) {
    print("🔥 LOG: Local Notification Handler ERROR: $e");
  }
}


// --------------------------------------------------------
// MAIN
// --------------------------------------------------------
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  print("🔥 LOG: Firebase Initialized");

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
      AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(androidNotificationChannel);

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission();
  print("🔥 LOG: Permission status = ${settings.authorizationStatus}");

  final token = await messaging.getToken();
  print("🔥 LOG: FCM Token = $token");


  // APP LAUNCHED FROM KILLED STATE
  final RemoteMessage? initialMessage =
  await FirebaseMessaging.instance.getInitialMessage();

  if (initialMessage != null) {
    print("🔥 LOG: App opened from TERMINATED. Message = ${json.encode(initialMessage.data)}");

    Future.delayed(const Duration(milliseconds: 500), () {
      _navigateToArticleDetail(initialMessage);
    });
  }


  // OPENED FROM BACKGROUND
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("===========================================");
    print("🔥 LOG: onMessageOpenedApp fired!");
    print("🔥 LOG: Message ID = ${message.messageId}");

    // Notification-level payload
    if (message.notification != null) {
      print("🔥 LOG: Notification Title = ${message.notification!.title}");
      print("🔥 LOG: Notification Body  = ${message.notification!.body}");
    } else {
      print("⚠️ LOG: message.notification is NULL");
    }

    // Data payload details
    if (message.data.isNotEmpty) {
      print("🔥 LOG: DATA Payload (raw) = ${message.data}");
      try {
        print("🔥 LOG: DATA Payload (json) = ${json.encode(message.data)}");
      } catch (e) {
        print("❌ ERROR encoding message.data: $e");
      }
    } else {
      print("⚠️ LOG: message.data is EMPTY");
    }

    // Individual values
    print("🔥 LOG: articleId = ${message.data['articleId']}");
    print("🔥 LOG: title      = ${message.data['title']}");
    print("🔥 LOG: body       = ${message.data['body']}");

    print("🔥 LOG: Calling _navigateToArticleDetail...");
    try {
      _navigateToArticleDetail(message);
    } catch (e) {
      print("❌ NAVIGATION ERROR in onMessageOpenedApp: $e");
    }

    print("===========================================");
  });
  ;


  // FOREGROUND MESSAGES
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("🔥 LOG: FOREGROUND message received!");
    print("🔥 LOG: DATA = ${json.encode(message.data)}");
    print("🔥 LOG: Notification title = ${message.notification?.title}");
    print("🔥 LOG:FOREGROUND message received! = ${message.notification?.body}");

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

    print("🔥 LOG: Foreground notification displayed");
  });


  runApp(MyApp());
}


// --------------------------------------------------------
// MyApp
// --------------------------------------------------------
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

            // unchanged themes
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
              '/home': (_) => ResponsiveLayout(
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
                    builder: (_) => ResponsiveLayout(
                      mobileBody: DetailTechPage(articleId: articleId),
                      tabletBody: DetailWebTechPage(articleId: articleId),
                      desktopBody: DetailWebTechPage(articleId: articleId),
                    ),
                  );

                case '/world':
                case '/trending':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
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
                    builder: (_) => ResponsiveLayout(
                      mobileBody: SportsScreen(),
                      tabletBody: SportsWebScreen(),
                      desktopBody: SportsWebScreen(),
                    ),
                  );

                case '/politics':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: PoliticsScreen(),
                      tabletBody: PoliticsWebScreen(),
                      desktopBody: PoliticsWebScreen(),
                    ),
                  );

                case '/entertainment':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: EntertainmentScreen(),
                      tabletBody: EntertainmentWebScreen(),
                      desktopBody: EntertainmentWebScreen(),
                    ),
                  );

                case '/economy':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: EconomyScreen(),
                      tabletBody: EconomyWebScreen(),
                      desktopBody: EconomyWebScreen(),
                    ),
                  );

                case '/science':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: TechnologyScreen(),
                      tabletBody: TechnologyWebScreen(),
                      desktopBody: TechnologyWebScreen(),
                    ),
                  );

                case '/travel':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: TravelScreen(),
                      tabletBody: TravelWebScreen(),
                      desktopBody: TravelWebScreen(),
                    ),
                  );

                case '/english':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: EnglishScreen(),
                      tabletBody: EnglishWebScreen(),
                      desktopBody: EnglishWebScreen(),
                    ),
                  );

                default:
                  return MaterialPageRoute(
                    builder: (_) => Scaffold(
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
