import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

import 'feature/English/EnglishWebScreen.dart';
import 'feature/English/englishScreen.dart';
import 'feature/detail/detailScreen.dart';
import 'feature/detail/detailWebScreen.dart';
import 'feature/econonmy/EconomyScreen.dart';
import 'feature/econonmy/EconomyWebScreen.dart';
import 'feature/entertainment/enterWebScreen.dart';
import 'feature/entertainment/entertainmentScreen.dart';
import 'feature/foryou/ForYouScreen.dart';
import 'feature/home/HomeScreen.dart';
import 'feature/home/HomeTabScreen.dart';
import 'feature/home/HomeWebScreen.dart';
import 'feature/bookmark/provider/bookmark_provider.dart';
import 'data/serices/tts/provider/TextSizeProvider.dart';
import 'core/theme/ThemeProvider.dart';
import 'core/utils/ResponsiveLayout.dart';
import 'feature/sports/sportsScreen.dart';
import 'feature/sports/sportsWebScreen.dart';
import 'feature/technology/technologyScreen.dart';
import 'feature/technology/technologyWebScreen.dart';
import 'feature/travel/TravelScreen.dart';
import 'feature/travel/travelWebScreen.dart';
import 'feature/trending/trending.dart';
import 'feature/trending/TrendingWebScreen.dart';
import 'feature/splash/spash.dart';
import 'feature/interest/SelectInterestsScreen.dart';
import 'feature/contact/contactUSPage.dart';
import 'feature/privacy/privacy.dart';
import 'feature/copyright/CopyrightScreen.dart';
import 'feature/bookmark/bookmark.dart';
import 'feature/download/DownloadScreen.dart';
import 'feature/politics/politicsScreen.dart';
import 'feature/politics/politicsWebScreen.dart';
import 'feature/mind_power/mind_power_screen.dart';
import 'feature/inspiration/inspiration_screen.dart';
import 'feature/success_stories/success_stories_screen.dart';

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

Future<String> getUniqueDeviceId() async {
  if (kIsWeb) {
    return 'web_${DateTime.now().millisecondsSinceEpoch}';
  }

  final deviceInfo = DeviceInfoPlugin();
  try {
    if (Platform.isAndroid) {
      return (await deviceInfo.androidInfo).id;
    }
    if (Platform.isIOS) {
      return (await deviceInfo.iosInfo).identifierForVendor ??
          DateTime.now().millisecondsSinceEpoch.toString();
    }
  } catch (e) {
    debugPrint("Error getting device ID: $e");
  }
  return DateTime.now().millisecondsSinceEpoch.toString();
}

Future<void> registerTokenToBackend(String userId, String token) async {
  try {
    await http.post(
      Uri.parse("https://news-backend-88pj.onrender.com/registerDeviceToken"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": userId, "token": token}),
    );
  } catch (e) {
    debugPrint("Failed to register token: $e");
  }
}

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Guard mobile-only system UI settings
  if (!kIsWeb) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  try {
    await Firebase.initializeApp();
    
    // Guard mobile-only Firebase messaging & tracking
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      await requestTrackingPermission();

      // Initialize Crashlytics
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
  } catch (e) {
    debugPrint("Initialization error: $e");
  }

  runApp(const MyApp());
}

Future<void> requestTrackingPermission() async {
  if (!kIsWeb) {
    try {
      await AppTrackingTransparency.requestTrackingAuthorization();
    } catch (e) {
      debugPrint("Tracking permission error: $e");
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: analytics);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ChangeNotifierProvider(create: (_) => TextSizeProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer2<TextSizeProvider, ThemeProvider>(
        builder: (context, textSize, theme, _) {
          final textTheme = TextTheme(
            bodyMedium: TextStyle(fontSize: textSize.textSize),
            bodyLarge: TextStyle(fontSize: textSize.textSize + 2),
            titleLarge: TextStyle(fontSize: textSize.textSize + 4),
          );

          return MaterialApp(
            navigatorKey: navigatorKey,
            navigatorObservers: [MyApp.observer],
            debugShowCheckedModeBanner: false,
            themeMode: theme.themeMode,
            theme: ThemeData(
              brightness: Brightness.light,
              textTheme: textTheme,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              textTheme: textTheme,
            ),
            initialRoute: '/',
            routes: {
              '/': (_) => const SplashScreen(),
              '/home': (_) => ResponsiveLayout(
                    mobileBody: const HomeScreen(),
                    tabletBody: const HomeTabScreen(),
                    desktopBody: const HomeWebScreen(),
                  ),
              '/foryou': (_) => const ForYouScreen(),
              '/interest': (_) => const SelectInterestsScreen(),
              '/contact': (_) => const ContactUsPage(),
              '/privacy': (_) => const PrivacyScreen(),
              '/copyright': (_) => const CopyrightScreen(),
              '/saved': (_) => const BookmarkPage(),
              '/downloads': (_) => const DownloadScreen(),
              '/mind_power': (_) => const MindPowerScreen(),
              '/inspiration': (_) => const InspirationScreen(),
              '/trending': (_) => const TrendingScreen(),

              '/success_stories': (_) => const SuccessStoriesScreen(),

            },
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/detail':
                  final id = settings.arguments as int;
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: DetailTechPage(articleId: id),
                          tabletBody: DetailTechPage(articleId: id),
                          desktopBody: DetailWebTechPage(articleId: id),
                        ),
                  );
                case '/trending':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const TrendingScreen(),
                          tabletBody: const TrendingScreen(),
                          desktopBody: const WorldScreen(),
                        ),
                  );
                case '/sports':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const SportsScreen(),
                          tabletBody: const SportsScreen(),
                          desktopBody: const SportsWebScreen(),
                        ),
                  );
                case '/politics':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const PoliticsScreen(),
                          tabletBody: const PoliticsScreen(),
                          desktopBody: const PoliticsWebScreen(),
                        ),
                  );
                case '/entertainment':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const EntertainmentScreen(),
                          tabletBody: const EntertainmentScreen(),
                          desktopBody: const EntertainmentWebScreen(),
                        ),
                  );
                case '/economy':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const EconomyScreen(),
                          tabletBody: const EconomyScreen(),
                          desktopBody: const EconomyWebScreen(),
                        ),
                  );
                case '/science':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const TechnologyScreen(),
                          tabletBody: const TechnologyScreen(),
                          desktopBody: const TechnologyWebScreen(),
                        ),
                  );
                case '/travel':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const TravelScreen(),
                          tabletBody: const TravelScreen(),
                          desktopBody: const TravelWebScreen(),
                        ),
                  );
                case '/english':
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                          mobileBody: const EnglishScreen(),
                          tabletBody: const EnglishScreen(),
                          desktopBody: const EnglishWebScreen(),
                        ),
                  );
                default:
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => const Scaffold(
                          body: Center(child: Text('Page not found')),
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
