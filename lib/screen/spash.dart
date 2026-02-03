import 'dart:async';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final String? deepLink;

  const SplashScreen({super.key, this.deepLink});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _handleNavigation();
  }
  Future<void> _handleNavigation() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted || _navigated) return;

    final uri = Uri.base;

    debugPrint("🔍 Splash check URI = $uri");

    // ✅ detect deep link
    if (uri.path.startsWith('/detail') || uri.fragment.startsWith('/detail')) {
      debugPrint("🚫 Splash redirect cancelled — deep link detected");
      return;
    }

    _navigated = true;
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {



    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Text(
          'CRESCENDO NEWS',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontFamily: "OrelegaOne",
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}