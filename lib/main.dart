import 'package:article_news/provider/ThemeProvider.dart';
import 'package:article_news/screen/CopyrightScreen.dart';
import 'package:article_news/screen/DownloadScreen.dart';
import 'package:article_news/screen/contactUSPage.dart';
import 'package:article_news/screen/detail/detailScreen.dart';
import 'package:article_news/screen/detail/detailWebScreen.dart';
import 'package:article_news/screen/notification.dart';
import 'package:article_news/screen/privacy.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:article_news/screen/spash.dart';
import 'package:article_news/screen/home/HomeScreen.dart';
import 'package:article_news/screen/home/HomeWebScreen.dart';
import 'package:article_news/screen/world/TrendingWebScreen.dart';
import 'package:article_news/screen/world/TrendingScreen.dart';
import 'package:article_news/screen/travel/TravelScreen.dart';
import 'package:article_news/screen/travel/travelWebScreen.dart';
import 'package:article_news/screen/entertainment/entertainmentScreen.dart';
import 'package:article_news/screen/entertainment/enterWebScreen.dart';
import 'package:article_news/screen/sportsWebScreen/sportsScreen.dart';
import 'package:article_news/screen/sportsWebScreen/sportsWebScreen.dart';
import 'package:article_news/screen/econonmy/EconomyScreen.dart';
import 'package:article_news/screen/econonmy/EconomyWebScreen.dart';
import 'package:article_news/screen/technology/technologyScreen.dart';
import 'package:article_news/screen/technology/technologyWebScreen.dart';
import 'package:article_news/screen/English/englishScreen.dart';
import 'package:article_news/screen/English/EnglishWebScreen.dart';
import 'package:article_news/screen/politicsScreen.dart';
import 'package:article_news/politicsWebScreen.dart';
import 'package:article_news/screen/bookmark.dart';
import 'package:article_news/ResponsiveLayout.dart';

import '../provider/bookmark_provider.dart';
import 'provider/TextSizeProvider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ChangeNotifierProvider(create: (_) => TextSizeProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()), // <-- 2. ADD PROVIDER
      ],
      // <-- 3. Use Consumer2 to listen to BOTH TextSize and Theme changes
      child: Consumer2<TextSizeProvider, ThemeProvider>(
        builder: (context, textSizeProvider, themeProvider, child) {
          final textSize = textSizeProvider.textSize;

          // Define dynamic text theme based on slider
          final dynamicTextTheme = TextTheme(
            bodyLarge: TextStyle(fontSize: textSize + 2),
            bodyMedium: TextStyle(fontSize: textSize),
            bodySmall: TextStyle(fontSize: textSize - 2),
            titleLarge: TextStyle(fontSize: textSize + 4),
            titleMedium: TextStyle(fontSize: textSize + 2),
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,

            // Bind the theme mode (Light/Dark/System)
            themeMode: themeProvider.themeMode,

            // 4. LIGHT THEME DEFINITION
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: Colors.white,
              cardColor: Colors.white,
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

            // 5. DARK THEME DEFINITION
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF121212), // Dark BG
              cardColor: const Color(0xFF1E1E1E), // Dark Card
              primaryColor: Colors.blue,
              dividerColor: Colors.grey[800],
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF121212),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              iconTheme: const IconThemeData(color: Colors.white),
              textTheme: dynamicTextTheme.apply(
                bodyColor: Colors.white, // White text in dark mode
                displayColor: Colors.white,
              ),
            ),

            // ROUTES BELOW
            initialRoute: '/',
            routes: {
              '/': (context) => SplashScreen(),
              '/home': (context) => ResponsiveLayout(
                mobileBody: HomeScreen(),
                tabletBody: HomeWebScreen(),
                desktopBody: HomeWebScreen(),
              ),
              '/contact': (context) => ResponsiveLayout(
                mobileBody: ContactUsPage(),
                tabletBody: ContactUsPage(),
                desktopBody: ContactUsPage(),
              ),
              '/support': (context) => ResponsiveLayout(
                mobileBody: ContactUsPage(),
                tabletBody: ContactUsPage(),
                desktopBody: ContactUsPage(),
              ),
              '/privacy': (context) => ResponsiveLayout(
                mobileBody: PrivacyScreen(),
                tabletBody: PrivacyScreen(),
                desktopBody: PrivacyScreen(),
              ),
              '/copyright': (context) => ResponsiveLayout(
                mobileBody: CopyrightScreen(),
                tabletBody: CopyrightScreen(),
                desktopBody: CopyrightScreen(),
              ),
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

                case '/trending':
                case '/world':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: TrendingScreen(),
                      tabletBody: WorldScreen(),
                      desktopBody: WorldScreen(),
                    ),
                  );

                case '/saved':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: BookmarkPage(),
                      tabletBody: BookmarkPage(),
                      desktopBody: BookmarkPage(),
                    ),
                  );
                case '/download':
                  return MaterialPageRoute(
                    builder: (_) => ResponsiveLayout(
                      mobileBody: DownloadScreen(),
                      tabletBody: BookmarkPage(),
                      desktopBody: BookmarkPage(),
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