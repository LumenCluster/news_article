import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

//  Firebase & Ads
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../data/serices/ads/interstitial_ad_helper.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../core/theme/ThemeProvider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../main.dart'; // for getUniqueDeviceId & registerTokenToBackend

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();

    debugPrint(" Splash initState: ${DateTime.now()}");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint(" First frame rendered: ${DateTime.now()}");
      _handleNavigation();
    });
  }

  //  MAIN LOGIC
  Future<void> _handleNavigation() async {
    final prefs = await SharedPreferences.getInstance();

    bool isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

    //  Run services in background (non-blocking)
    _initServices();

    //  Splash delay (for UX only)
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    if (kIsWeb) {
      Navigator.pushReplacementNamed(context, '/home');
      return;
    }

    if (isFirstLaunch) {
      await prefs.setBool('isFirstLaunch', false);
      Navigator.pushReplacementNamed(context, '/interest');
    } else {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  //  BACKGROUND INITIALIZATION
  Future<void> _initServices() async {
    try {
      // Ads
      await MobileAds.instance.initialize();
      InterstitialAdService.loadAd();

      // Notifications
      await FirebaseMessaging.instance.requestPermission();

      String? token = await FirebaseMessaging.instance.getToken();
      String userId = await getUniqueDeviceId();

      if (token != null) {
        registerTokenToBackend(userId, token); //  no await (important)
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        registerTokenToBackend(userId, newToken);
      });

    } catch (e) {
      print("Init error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final textSize = Provider.of<TextSizeProvider>(context).textSize;
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'CRESCENDO NEWS',
              style: TextStyle(
                fontSize: textSize + 12,
                fontWeight: FontWeight.bold,
                color: textColor,
                fontFamily: "OrelegaOne",
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            //  Loading Indicator (better UX)
            // const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}