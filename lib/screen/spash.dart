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

    final navigator = Navigator.of(context);
    debugPrint("🟡 Splash checking navigator.canPop = ${navigator.canPop()}");

    final uri = Uri.base;
    final deepLinkPath = uri.fragment.isNotEmpty ? uri.fragment : uri.path;

    debugPrint("🌍 Splash deepLink = $deepLinkPath");

    if (deepLinkPath.startsWith('/detail')) {
      debugPrint("🚫 Splash skipped: deep link detected");
      return;
    }

    if (navigator.canPop()) {
      debugPrint("🛑 Splash aborted: another route already pushed");
      return;
    }

    debugPrint("➡️ Splash navigating to Home");
    _navigated = true;
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
