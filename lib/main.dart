import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/services.dart';
import 'package:article_news/feature/trending/trending.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:device_preview/device_preview.dart'; // 1. Add this import
import 'package:flutter/foundation.dart';
// ================= FIREBASE =================
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// ================= DEVICE / BACKEND =================
import 'package:device_info_plus/device_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ================= PROVIDERS =================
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
// ================= LAYOUT =================
import 'core/utils/ResponsiveLayout.dart';

import 'feature/sports/sportsScreen.dart';
import 'feature/sports/sportsWebScreen.dart';
import 'feature/technology/technologyScreen.dart';
import 'feature/technology/technologyWebScreen.dart';
import 'feature/travel/TravelScreen.dart';
import 'feature/travel/travelWebScreen.dart';
import 'feature/trending/TrendingWebScreen.dart';
import 'feature/splash/spash.dart';
import 'feature/interest/SelectInterestsScreen.dart';
// ================= STATIC SCREENS =================
import 'feature/contact/contactUSPage.dart';
import 'feature/privacy/privacy.dart';
import 'feature/copyright/CopyrightScreen.dart';
import 'feature/bookmark/bookmark.dart';
import 'feature/download/DownloadScreen.dart';
// ================= CATEGORY SCREENS =================

import 'feature/politics/politicsScreen.dart';
import 'feature/politics/politicsWebScreen.dart';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';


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
  final deviceInfo = DeviceInfoPlugin();
  if (Platform.isAndroid) {
    return (await deviceInfo.androidInfo).id ??
        DateTime.now().millisecondsSinceEpoch.toString();
  }
  if (Platform.isIOS) {
    return (await deviceInfo.iosInfo).identifierForVendor ??
        DateTime.now().millisecondsSinceEpoch.toString();
  }
  return DateTime.now().millisecondsSinceEpoch.toString();
}

// ================= REGISTER TOKEN =================
Future<void> registerTokenToBackend(String userId, String token) async {
  await http.post(
    Uri.parse("https://news-backend-88pj.onrender.com/registerDeviceToken"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"userId": userId, "token": token}),
  );
}

// ================= BACKGROUND HANDLER =================
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
}

// ================= APP ROOT =================

void main() async {
  final startTime = DateTime.now();
  debugPrint("App start: $startTime");

  WidgetsFlutterBinding.ensureInitialized();
  debugPrint(" Binding initialized: ${DateTime.now().difference(startTime).inMilliseconds} ms");

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  debugPrint(" UI mode set: ${DateTime.now().difference(startTime).inMilliseconds} ms");

  final firebaseStart = DateTime.now();
  await Firebase.initializeApp();
  debugPrint(" Firebase initialized in: ${DateTime.now().difference(firebaseStart).inMilliseconds} ms");

  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  debugPrint(" Background handler set: ${DateTime.now().difference(startTime).inMilliseconds} ms");

  await requestTrackingPermission();


  runApp(const MyApp());
  debugPrint("🎉 runApp called at: ${DateTime.now().difference(startTime).inMilliseconds} ms");
}


Future<void> requestTrackingPermission() async {
  await AppTrackingTransparency.requestTrackingAuthorization();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
            titleLarge: TextStyle(fontSize: textSize.textSize + 4),
          );

          return MaterialApp(


            navigatorKey: navigatorKey,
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

            // ================= ROUTES =================
            initialRoute: '/',
            routes: {
              '/': (_) => SplashScreen(),

              '/home':
                  (_) => ResponsiveLayout(
                    mobileBody: HomeScreen(),
                    tabletBody: HomeTabScreen(),
                    desktopBody: HomeWebScreen(),
                  ),

              '/foryou':
                  (_) => ResponsiveLayout(
                    mobileBody: ForYouScreen(),
                    tabletBody: ForYouScreen(),
                    desktopBody: HomeWebScreen(),
                  ),

              '/interest':
                  (_) => ResponsiveLayout(
                    mobileBody: SelectInterestsScreen(),
                    tabletBody: SelectInterestsScreen(),
                    desktopBody: HomeWebScreen(),
                  ),

              '/contact': (_) => ContactUsPage(),
              '/privacy': (_) => PrivacyScreen(),
              '/copyright': (_) => CopyrightScreen(),
              '/saved': (_) => BookmarkPage(),
              '/downloads': (_) => DownloadScreen(),
            },

            // ================= DYNAMIC ROUTES =================
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/detail':
                  final id = settings.arguments as int;
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: DetailTechPage(articleId: id),
                          tabletBody: DetailTechPage(articleId: id),
                          desktopBody: DetailWebTechPage(articleId: id),
                        ),
                  );

                case '/trending':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: TrendingScreen(),
                          tabletBody: TrendingScreen(),
                          desktopBody: WorldScreen(),
                        ),
                  );

                case '/sports':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: SportsScreen(),
                          tabletBody: SportsScreen(),
                          desktopBody: SportsWebScreen(),
                        ),
                  );

                case '/politics':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: PoliticsScreen(),
                          tabletBody: PoliticsScreen(),
                          desktopBody: PoliticsWebScreen(),
                        ),
                  );

                case '/entertainment':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: EntertainmentScreen(),
                          tabletBody: EntertainmentScreen(),
                          desktopBody: EntertainmentWebScreen(),
                        ),
                  );

                case '/economy':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: EconomyScreen(),
                          tabletBody: EconomyScreen(),
                          desktopBody: EconomyWebScreen(),
                        ),
                  );

                case '/science':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: TechnologyScreen(),
                          tabletBody: TechnologyScreen(),
                          desktopBody: TechnologyWebScreen(),
                        ),
                  );

                case '/travel':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: TravelScreen(),
                          tabletBody: TravelScreen(),
                          desktopBody: TravelWebScreen(),
                        ),
                  );

                case '/english':
                  return MaterialPageRoute(
                    builder:
                        (_) => ResponsiveLayout(
                          mobileBody: EnglishScreen(),
                          tabletBody: EnglishScreen(),
                          desktopBody: EnglishWebScreen(),
                        ),
                  );

                default:
                  return MaterialPageRoute(
                    builder:
                        (_) => const Scaffold(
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

//widget work
Future<void> saveHeadline() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString("headline", "Breaking: Flutter Widgets on iOS!");
}

