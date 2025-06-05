import 'package:article_news/screen/English/EnglishWebScreen.dart';
import 'package:article_news/screen/econonmy/EconomyScreen.dart';
import 'package:article_news/screen/sportsWebScreen/sportsScreen.dart';
import 'package:article_news/screen/sportsWebScreen/sportsWebScreen.dart';
import 'package:article_news/screen/travel/TravelScreen.dart';
import 'package:article_news/screen/bookmark.dart';
import 'package:article_news/screen/econonmy/EconomyWebScreen.dart';
import 'package:article_news/screen/English/englishScreen.dart';
import 'package:article_news/screen/entertainment/enterWebScreen.dart';
import 'package:article_news/screen/entertainment/entertainmentScreen.dart';
import 'package:article_news/screen/home/HomeWebScreen.dart';
import 'package:article_news/screen/notification.dart';
import 'package:article_news/screen/technology/technologyScreen.dart';
import 'package:article_news/screen/technology/technologyWebScreen.dart';
import 'package:article_news/screen/travel/travelWebScreen.dart';
import 'package:article_news/screen/world/TrendingWebScreen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:article_news/screen/home/HomeScreen.dart';
import 'package:article_news/screen/spash.dart';
import '../provider/bookmark_provider.dart'; // <-- Make sure this path is correct
import 'package:flutter/foundation.dart' show kIsWeb;

void main() {
  runApp(MyApp());
}


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BookmarkProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/':
              return MaterialPageRoute(builder: (_) =>  SplashScreen());
            case '/home':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const HomeWebScreen() :  HomeScreen());
              case '/world':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const WorldScreen() : const TrendingScreen());
            case '/trending':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const WorldScreen() : const TrendingScreen());
            case '/saved':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const BookmarkPage() : const BookmarkPage());
            case '/sports':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const SportsWebScreen() : const SportsScreen());

            case '/entertainment':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const EntertainmentWebScreen() : const EntertainmentScreen());
            case '/economy':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const EconomyWebScreen() : const EconomyScreen());
            case '/science':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const TechnologyWebScreen() : const TechnologyScreen());
            case '/travel':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const TravelWebScreen() : const TravelScreen());
            case '/english':
              return MaterialPageRoute(builder: (_) => kIsWeb ? const EnglishWebScreen() : const EnglishScreen());
            // default:
            //   return MaterialPageRoute(builder: (_) => const NotFoundPage());
          }
        },
      ),
    );
  }

}

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => BookmarkProvider(),
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         initialRoute: '/',
//         routes: {
//           '/': (context) => SplashScreen(),
//           '/home': (context) => HomeScreen(),
//           '/trending': (context) => TrendingScreen(),
//           '/saved': (context) => BookmarkPage(),
//           '/world': (context) => TrendingScreen(),
//           '/entertainment': (context) => EntertainmentScreen(),
//           '/economy': (context) => EconomyScreen(),
//           '/science': (context) => TechnologyScreen(),
//           '/travel': (context) => TravelScreen(),
//           '/english': (context) => EnglishScreen(),
//         },
//       ),
//     );
//   }
// }     do chnages here for both mobile and web