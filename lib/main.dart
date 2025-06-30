import 'package:article_news/screen/contactUSPage.dart';
import 'package:article_news/screen/detail/detailScreen.dart';
import 'package:article_news/screen/detail/detailWebScreen.dart';
import 'package:article_news/screen/notification.dart';
import 'package:article_news/screen/privacy.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
              return MaterialPageRoute(builder: (_) => SplashScreen());

            case '/home':
              return MaterialPageRoute(
                builder: (_) => ResponsiveLayout(
                  mobileBody: HomeScreen(),
                  tabletBody: HomeWebScreen(),
                  desktopBody: HomeWebScreen(),
                ),
              );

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

            case '/contact':
              return MaterialPageRoute(
                builder: (_) => ResponsiveLayout(
                  mobileBody: ContactUsPage(),
                  tabletBody: ContactUsPage(),
                  desktopBody: ContactUsPage(),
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

            case '/privacy':
              return MaterialPageRoute(
                builder: (_) => ResponsiveLayout(
                  mobileBody: PrivacyScreen(),
                  tabletBody: PrivacyScreen(),
                  desktopBody: PrivacyScreen(),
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
      ),
    );
  }
}



// import 'package:article_news/politicsWebScreen.dart';
// import 'package:article_news/screen/English/EnglishWebScreen.dart';
// import 'package:article_news/screen/econonmy/EconomyScreen.dart';
// import 'package:article_news/screen/politicsScreen.dart';
// import 'package:article_news/screen/sportsWebScreen/sportsScreen.dart';
// import 'package:article_news/screen/sportsWebScreen/sportsWebScreen.dart';
// import 'package:article_news/screen/travel/TravelScreen.dart';
// import 'package:article_news/screen/bookmark.dart';
// import 'package:article_news/screen/econonmy/EconomyWebScreen.dart';
// import 'package:article_news/screen/English/englishScreen.dart';
// import 'package:article_news/screen/entertainment/enterWebScreen.dart';
// import 'package:article_news/screen/entertainment/entertainmentScreen.dart';
// import 'package:article_news/screen/home/HomeWebScreen.dart';
// import 'package:article_news/screen/notification.dart';
// import 'package:article_news/screen/technology/technologyScreen.dart';
// import 'package:article_news/screen/technology/technologyWebScreen.dart';
// import 'package:article_news/screen/travel/travelWebScreen.dart';
// import 'package:article_news/screen/world/TrendingWebScreen.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:article_news/screen/home/HomeScreen.dart';
// import 'package:article_news/screen/spash.dart';
// import '../provider/bookmark_provider.dart'; // <-- Make sure this path is correct
// import 'package:flutter/foundation.dart' show kIsWeb;
//
// void main() {
//   runApp(MyApp());
// }
//
//
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider(
//       create: (_) => BookmarkProvider(),
//       child: MaterialApp(
//         debugShowCheckedModeBanner: false,
//         initialRoute: '/',
//         onGenerateRoute: (settings) {
//           switch (settings.name) {
//             case '/':
//               return MaterialPageRoute(builder: (_) =>  SplashScreen());
//             case '/home':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const HomeWebScreen() :  HomeScreen());
//             case '/world':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const WorldScreen() : const TrendingScreen());
//             case '/trending':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const WorldScreen() : const TrendingScreen());
//             case '/saved':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const BookmarkPage() : const BookmarkPage());
//             case '/sports':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const SportsWebScreen() : const SportsScreen());
//             case '/politics':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const PoliticsWebScreen() : const PoliticsScreen());
//             case '/entertainment':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const EntertainmentWebScreen() : const EntertainmentScreen());
//             case '/economy':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const EconomyWebScreen() : const EconomyScreen());
//             case '/science':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const TechnologyWebScreen() : const TechnologyScreen());
//             case '/travel':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const TravelWebScreen() : const TravelScreen());
//             case '/english':
//               return MaterialPageRoute(builder: (_) => kIsWeb ? const EnglishWebScreen() : const EnglishScreen());
//           // default:
//           //   return MaterialPageRoute(builder: (_) => const NotFoundPage());
//           }
//         },
//       ),
//     );
//   }
//
// }
//
// // class MyApp extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return ChangeNotifierProvider(
// //       create: (_) => BookmarkProvider(),
// //       child: MaterialApp(
// //         debugShowCheckedModeBanner: false,
// //         initialRoute: '/',
// //         routes: {
// //           '/': (context) => SplashScreen(),
// //           '/home': (context) => HomeScreen(),
// //           '/trending': (context) => TrendingScreen(),
// //           '/saved': (context) => BookmarkPage(),
// //           '/world': (context) => TrendingScreen(),
// //           '/entertainment': (context) => EntertainmentScreen(),
// //           '/economy': (context) => EconomyScreen(),
// //           '/science': (context) => TechnologyScreen(),
// //           '/travel': (context) => TravelScreen(),
// //           '/english': (context) => EnglishScreen(),
// //         },
// //       ),
// //     );
// //   }
// // }     do chnages here for both mobile and web
//
//
//
//
// // import 'package:article_news/screen/notification.dart';
// // import 'package:flutter/material.dart';
// // import 'package:provider/provider.dart';
// // import '../provider/bookmark_provider.dart';
// // import 'package:flutter/foundation.dart' show kIsWeb;
// //
// // // Screens
// // import 'package:article_news/screen/spash.dart';
// // import 'package:article_news/screen/home/HomeScreen.dart';
// // import 'package:article_news/screen/home/HomeWebScreen.dart';
// // import 'package:article_news/screen/world/TrendingWebScreen.dart';
// // import 'package:article_news/screen/travel/TravelScreen.dart';
// // import 'package:article_news/screen/travel/travelWebScreen.dart';
// // import 'package:article_news/screen/entertainment/entertainmentScreen.dart';
// // import 'package:article_news/screen/entertainment/enterWebScreen.dart';
// // import 'package:article_news/screen/sportsWebScreen/sportsScreen.dart';
// // import 'package:article_news/screen/sportsWebScreen/sportsWebScreen.dart';
// // import 'package:article_news/screen/econonmy/EconomyScreen.dart';
// // import 'package:article_news/screen/econonmy/EconomyWebScreen.dart';
// // import 'package:article_news/screen/technology/technologyScreen.dart';
// // import 'package:article_news/screen/technology/technologyWebScreen.dart';
// // import 'package:article_news/screen/English/englishScreen.dart';
// // import 'package:article_news/screen/English/EnglishWebScreen.dart';
// // import 'package:article_news/screen/bookmark.dart';
// // import 'ResponsiveLayout.dart';
// //
// // void main() {
// //   runApp(MyApp());
// // }
// //
// // class MyApp extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return ChangeNotifierProvider(
// //       create: (_) => BookmarkProvider(),
// //       child: MaterialApp(
// //         debugShowCheckedModeBanner: false,
// //         initialRoute: '/',
// //         onGenerateRoute: (settings) {
// //           switch (settings.name) {
// //             case '/':
// //               return MaterialPageRoute(builder: (_) => SplashScreen());
// //
// //             case '/home':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: HomeScreen(),
// //                   tabletBody: HomeWebScreen(),
// //                   desktopBody: HomeWebScreen(),
// //                 ),
// //               );
// //
// //             case '/world':
// //             case '/trending':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: TrendingScreen(),
// //                   tabletBody: WorldScreen(),
// //                   desktopBody: WorldScreen(),
// //                 ),
// //               );
// //
// //             case '/saved':
// //               return MaterialPageRoute(
// //                 builder: (_) => BookmarkPage(), // Same for all
// //               );
// //
// //             case '/sports':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: SportsScreen(),
// //                   tabletBody: SportsWebScreen(),
// //                   desktopBody: SportsWebScreen(),
// //                 ),
// //               );
// //
// //             case '/entertainment':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: EntertainmentScreen(),
// //                   tabletBody: EntertainmentWebScreen(),
// //                   desktopBody: EntertainmentWebScreen(),
// //                 ),
// //               );
// //
// //             case '/economy':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: EconomyScreen(),
// //                   tabletBody: EconomyWebScreen(),
// //                   desktopBody: EconomyWebScreen(),
// //                 ),
// //               );
// //
// //             case '/science':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: TechnologyScreen(),
// //                   tabletBody: TechnologyWebScreen(),
// //                   desktopBody: TechnologyWebScreen(),
// //                 ),
// //               );
// //
// //             case '/travel':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: TravelScreen(),
// //                   tabletBody: TravelWebScreen(),
// //                   desktopBody: TravelWebScreen(),
// //                 ),
// //               );
// //
// //             case '/english':
// //               return MaterialPageRoute(
// //                 builder: (_) => ResponsiveLayout(
// //                   mobileBody: EnglishScreen(),
// //                   tabletBody: EnglishWebScreen(),
// //                   desktopBody: EnglishWebScreen(),
// //                 ),
// //               );
// //
// //             default:
// //               return MaterialPageRoute(
// //                 builder: (_) => Scaffold(
// //                   body: Center(child: Text("Page not found")),
// //                 ),
// //               );
// //           }
// //         },
// //       ),
// //     );
// //   }
// // }
