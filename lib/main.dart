import 'dart:convert';
import 'package:article_news/screen/notification.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

// PROVIDERS
import 'provider/bookmark_provider.dart';
import 'provider/TextSizeProvider.dart';
import 'provider/ThemeProvider.dart';

// SCREENS
import 'screen/spash.dart';
import 'screen/home/HomeScreen.dart';
import 'screen/home/HomeWebScreen.dart';
import 'screen/ForYouScreen.dart';
import 'screen/SelectInterestsScreen.dart';
import 'screen/contactUSPage.dart';
import 'screen/privacy.dart';
import 'screen/CopyrightScreen.dart';
import 'screen/bookmark.dart';
import 'screen/DownloadScreen.dart';

// DETAILS
import 'screen/detail/detailScreen.dart';
import 'screen/detail/detailWebScreen.dart';

// CATEGORIES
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

// LAYOUT
import 'ResponsiveLayout.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Switch to path routing (removes # from URLs)
  setUrlStrategy(PathUrlStrategy());

  // 🔍 GLOBAL STARTUP LOGS
  debugPrint("🌍 FULL URL: ${Uri.base}");
  debugPrint("🌍 URL FRAGMENT (#): ${Uri.base.fragment}");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget

{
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
        builder: (context, textSizeProvider, themeProvider, _) {
          // ✅ Use path+query (fragment no longer needed)
          final initialRoute = Uri.base.hasQuery
              ? "${Uri.base.path}?${Uri.base.query}"
              : Uri.base.path;

          debugPrint("🚀 Starting app with initialRoute = $initialRoute");

          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            initialRoute: initialRoute,

            onGenerateRoute: (RouteSettings settings) {
              debugPrint("➡️ Route requested: ${settings.name}");

              final Uri uri = Uri.parse(settings.name ?? '');

              // =============================
              // ✅ DETAIL DEEP LINK
              // =============================
              if (uri.path.startsWith('/detail')) {
                final int? articleId =
                    int.tryParse(uri.queryParameters['id'] ?? '') ??
                        (uri.pathSegments.isNotEmpty
                            ? int.tryParse(uri.pathSegments.last)
                            : null);

                debugPrint("📰 Detail route detected, ID = $articleId");

                if (articleId != null) {
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (_) => ResponsiveLayout(
                      mobileBody: DetailTechPage(articleId: articleId),
                      tabletBody: DetailWebTechPage(articleId: articleId),
                      desktopBody: DetailWebTechPage(articleId: articleId),
                    ),
                  );
                }
              }

              // =============================
              // ROOT ROUTE
              // =============================
              if (uri.path == '/') {
                debugPrint("🏁 Root route hit");
                return MaterialPageRoute(
                  builder: (_) => const SplashScreen(),
                );
              }


              // =============================
              // NORMAL ROUTES
              // =============================
              switch (uri.path) {
                case '/home':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: HomeScreen(),
                      tabletBody: HomeWebScreen(),
                      desktopBody: HomeWebScreen(),
                    ),
                  );
                case '/foryou':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: ForYouScreen(),
                      tabletBody: HomeWebScreen(),
                      desktopBody: HomeWebScreen(),
                    ),
                  );
                case '/contact':
                  return MaterialPageRoute(builder: (_) => ContactUsPage());
                case '/privacy':
                  return MaterialPageRoute(builder: (_) => PrivacyScreen());
                case '/copyright':
                  return MaterialPageRoute(builder: (_) => CopyrightScreen());
                case '/world':
                case '/trending':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: TrendingScreen(),
                      tabletBody: WorldScreen(),
                      desktopBody: WorldScreen(),
                    ),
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
                case '/technology':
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
                    builder: (_) => const Scaffold(
                      body: Center(child: Text("404 – Page not found")),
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



