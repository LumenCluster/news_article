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
import 'provider/TextSizeProvider.dart'; // ADD THIS

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ChangeNotifierProvider(create: (_) => TextSizeProvider()), // ADD THIS
      ],
      child: Consumer<TextSizeProvider>(
        builder: (context, textSizeProvider, child) {
          final textSize = textSizeProvider.textSize;

          return MaterialApp(
            debugShowCheckedModeBanner: false,

            // APPLY GLOBAL TEXT SIZE HERE
            theme: ThemeData(
              textTheme: TextTheme(
                bodyLarge: TextStyle(fontSize: textSize + 2),
                bodyMedium: TextStyle(fontSize: textSize),
                bodySmall: TextStyle(fontSize: textSize - 2),
                titleLarge: TextStyle(fontSize: textSize + 4),
                titleMedium: TextStyle(fontSize: textSize + 2),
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
