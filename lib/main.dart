import 'dart:convert';
import 'package:article_news/screen/notification.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --------------------------------------------------------------
// PROVIDERS
// --------------------------------------------------------------
import 'provider/bookmark_provider.dart';
import 'provider/TextSizeProvider.dart';
import 'provider/ThemeProvider.dart';

// --------------------------------------------------------------
// SCREENS
// --------------------------------------------------------------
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

// Notifications
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// --------------------------------------------------------
// Global Navigator Key for navigation after app is killed
// --------------------------------------------------------
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// --------------------------------------------------------
// Local Notification Plugin
// --------------------------------------------------------
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

// --------------------------------------------------------
// Background / Inactive FCM Handler (Minimal)
// The OS handles the display for combined payloads.
// --------------------------------------------------------
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

// --------------------------------------------------------
// Navigation Helper Function
// --------------------------------------------------------
void _navigateToArticleDetail(RemoteMessage message) {
  final Map<String, dynamic> data = message.data;
  final String? articleId = data['articleId'];
  print("Attempting to navigate with articleId: $articleId");

  if (articleId != null) {
    // Navigate using the global key
    navigatorKey.currentState?.pushNamed(
      '/detail',
      arguments: int.tryParse(articleId),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

  // Local Notification setup
  const androidSettings = AndroidInitializationSettings("@mipmap/ic_launcher");
  const iosSettings = DarwinInitializationSettings();
  const initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // Request iOS permissions
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission(alert: true, badge: true, sound: true);

  // ------------------------------------------------------
  // ⭐ FIX: Handle notification tap when the app is killed (terminated)
  // The logic is moved here and wrapped in a post-frame callback
  // to prevent race conditions with the Material App initialization.
  // ------------------------------------------------------
  final RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    // Delay navigation until the MaterialApp widget is fully built and the navigatorKey is attached.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateToArticleDetail(initialMessage);
    });
  }

  // ------------------------------------------------------
  // Handle notification tap when the app is in the background
  // ------------------------------------------------------
  FirebaseMessaging.onMessageOpenedApp.listen(_navigateToArticleDetail);

  // Foreground message handler (App is open)
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    flutterLocalNotificationsPlugin.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          "my_channel",
          "App Notifications",
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: json.encode(message.data),
    );
  });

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
            // Attach the global key
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,

            // ---------------- LIGHT THEME ----------------
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: Colors.white,
              primaryColor: Colors.blue,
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

            // ---------------- DARK THEME ----------------
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF121212),
              primaryColor: Colors.blue,
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF121212),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              textTheme: dynamicTextTheme.apply(
                bodyColor: Colors.white,
                displayColor: Colors.white,
              ),
            ),

            // ------------------------------------------------------
            // ROUTES
            // ------------------------------------------------------
            initialRoute: '/',
            routes: {
              '/': (context) => SplashScreen(),

              '/home': (context) => ResponsiveLayout(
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
                // Ensure arguments is an integer, or handle error gracefully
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
                  return MaterialPageRoute(
                    builder: (_) => BookmarkPage(),
                  );

                case '/downloads':
                  return MaterialPageRoute(
                    builder: (_) => DownloadScreen(),
                  );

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