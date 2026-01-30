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

  // Future<void> _handleNavigation() async {
  //   await Future.delayed(const Duration(seconds: 3));
  //   if (!mounted || _navigated) return;
  //
  //   // Check the current route. If we are NOT on the splash screen anymore
  //   // (because a deep link took us elsewhere), don't do anything.
  //   final currentRoute = ModalRoute.of(context)?.settings.name;
  //
  //   if (currentRoute != null && currentRoute != '/') {
  //     debugPrint("🚫 Deep link detected (currently on $currentRoute), cancelling splash redirect.");
  //     return;
  //   }
  //
  //   _navigated = true;
  //   Navigator.pushReplacementNamed(context, '/home');
  // }
  // Future<void> _handleNavigation() async {
  //   await Future.delayed(const Duration(seconds: 3));
  //   if (!mounted || _navigated) return;
  //
  //   _navigated = true;
  //   Navigator.pushReplacementNamed(context, '/home');
  // }

  // Future<void> _handleNavigation() async {
  //   await Future.delayed(const Duration(seconds: 3));
  //   if (!mounted || _navigated) return;
  //
  //   final navigator = Navigator.of(context);
  //
  //   final uri = Uri.base;
  //   final deepLinkPath = uri.fragment.isNotEmpty ? uri.fragment : uri.path;
  //
  //   debugPrint("🌍 Splash deepLink = $deepLinkPath");
  //
  //   // ✅ Handle deep link
  //   if (deepLinkPath.startsWith('/detail')) {
  //     debugPrint("🔗 Splash navigating to deep link");
  //     _navigated = true;
  //     Navigator.pushReplacementNamed(context, deepLinkPath);
  //     return;
  //   }
  //
  //   if (navigator.canPop()) {
  //     debugPrint("🛑 Splash aborted: another route already pushed");
  //     return;
  //   }
  //
  //   debugPrint("➡️ Splash navigating to Home");
  //   _navigated = true;
  //   Navigator.pushReplacementNamed(context, '/home');
  // }

  // Future<void> _handleNavigation() async {
  //   await Future.delayed(const Duration(seconds: 3));
  //   if (!mounted || _navigated) return;
  //
  //   final navigator = Navigator.of(context);
  //   debugPrint("🟡 Splash checking navigator.canPop = ${navigator.canPop()}");
  //
  //   final uri = Uri.base;
  //   final deepLinkPath = uri.fragment.isNotEmpty ? uri.fragment : uri.path;
  //
  //   debugPrint("🌍 Splash deepLink = $deepLinkPath");
  //
  //   if (deepLinkPath.startsWith('/detail')) {
  //     debugPrint("🚫 Splash skipped: deep link detected");
  //     return;
  //   }
  //
  //   if (navigator.canPop()) {
  //     debugPrint("🛑 Splash aborted: another route already pushed");
  //     return;
  //   }
  //
  //   debugPrint("➡️ Splash navigating to Home");
  //   _navigated = true;
  //   Navigator.pushReplacementNamed(context, '/home');
  // }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}