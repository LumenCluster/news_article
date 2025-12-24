import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../provider/TextSizeProvider.dart'; // import your provider
import '../provider/ThemeProvider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Timer(const Duration(seconds: 3), () {
        // Navigate to home screen after 3 seconds
        Navigator.pushReplacementNamed(context, '/home');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final textSize = Provider.of<TextSizeProvider>(context).textSize;
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic BG
      body: Center(
        child: Text(
          'CRESCENDO NEWS',
          style: TextStyle(
            fontSize: textSize + 12, // scaled relative to global text size
            fontWeight: FontWeight.bold,
            color: textColor, // Dynamic Text Color
            fontFamily: "OrelegaOne",
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
