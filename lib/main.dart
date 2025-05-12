import 'package:article_news/screen/EconomyScreen.dart';
import 'package:article_news/screen/TravelScreen.dart';
import 'package:article_news/screen/bookmark.dart';
import 'package:article_news/screen/englishScreen.dart';
import 'package:article_news/screen/entertainmentScreen.dart';
import 'package:article_news/screen/notification.dart';
import 'package:article_news/screen/technologyScreen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:article_news/screen/HomeScreen.dart';
import 'package:article_news/screen/spash.dart';
import '../provider/bookmark_provider.dart'; // <-- Make sure this path is correct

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
        routes: {
          '/': (context) => SplashScreen(),
          '/home': (context) => HomeScreen(),
          '/trending': (context) => TrendingScreen(),
          '/saved': (context) => BookmarkPage(),
          '/world': (context) => TrendingScreen(),
          '/entertainment': (context) => EntertainmentScreen(),
          '/economy': (context) => EconomyScreen(),
          '/science': (context) => TechnologyScreen(),
          '/travel': (context) => TravelScreen(),
          '/english': (context) => EnglishScreen(),
        },
      ),
    );
  }
}
