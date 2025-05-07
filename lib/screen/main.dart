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
        },
      ),
    );
  }
}
