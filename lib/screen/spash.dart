import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../provider/TextSizeProvider.dart';
import '../provider/ThemeProvider.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // 1. Define the timer at the class level so dispose() can see it
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleNavigation();
    });
  }

  // 2. This cleans up the timer if the widget is destroyed
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handleNavigation() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;

    // 3. Start the timer and save it to our variable
    _timer = Timer(const Duration(seconds: 3), () async {

      // 4. THE FIX: If the app already moved to the Detail page via a link,
      // 'mounted' will be false, and this code will stop here.
      if (!mounted) return;

      if (isFirstLaunch) {
        await prefs.setBool('isFirstLaunch', false);
        Navigator.pushReplacementNamed(context, '/interest');
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    });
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
        child: Text(
          'CRESCENDO NEWS',
          style: TextStyle(
            fontSize: textSize + 12,
            fontWeight: FontWeight.bold,
            color: textColor,
            fontFamily: "OrelegaOne",
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen> {
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _handleNavigation();
//     });
//   }
//
//   Future<void> _handleNavigation() async {
//     final prefs = await SharedPreferences.getInstance();
//
//     // Check if app is opened for the first time
//     bool isFirstLaunch = prefs.getBool('isFirstLaunch') ?? true;
//
//     Timer(const Duration(seconds: 3), () async {
//       if (isFirstLaunch) {
//         // Mark first launch as completed
//         await prefs.setBool('isFirstLaunch', false);
//
//         // Navigate to Interest screen
//         Navigator.pushReplacementNamed(context, '/interest');
//       } else {
//         // Navigate to Home screen
//         Navigator.pushReplacementNamed(context, '/home');
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final textSize = Provider.of<TextSizeProvider>(context).textSize;
//     final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
//
//     final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
//     final Color textColor = isDark ? Colors.white : Colors.black;
//
//     return Scaffold(
//       backgroundColor: bgColor,
//       body: Center(
//         child: Text(
//           'CRESCENDO NEWS',
//           style: TextStyle(
//             fontSize: textSize + 12,
//             fontWeight: FontWeight.bold,
//             color: textColor,
//             fontFamily: "OrelegaOne",
//             letterSpacing: 1.5,
//           ),
//         ),
//       ),
//     );
//   }
// }
