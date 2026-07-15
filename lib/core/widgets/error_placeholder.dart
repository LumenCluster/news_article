import 'package:flutter/material.dart';
import 'base_button.dart';

class ErrorPlaceholder extends StatelessWidget {
  final bool isDark;
  final double textSize;
  final VoidCallback onActionPressed;

  const ErrorPlaceholder({
    super.key,
    required this.isDark,
    required this.textSize,
    required this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color errorBgColor = isDark ? Colors.grey[900]! : Colors.grey[200]!;
    final Color errorIconColor = isDark ? Colors.white60 : Colors.grey[600]!;
    final Color errorTextColor = isDark ? Colors.white : Colors.black;
    final Color errorSubtextColor = isDark ? Colors.white70 : Colors.black54;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
        decoration: BoxDecoration(
          color: errorBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.wifi_off_rounded, size: 40, color: errorIconColor),
            const SizedBox(height: 12),
            Text(
              "Connection Error",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: textSize,
                color: errorTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Please check your network. Go to download screen to see your downloaded articles.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: textSize * 0.9,
                color: errorSubtextColor,
              ),
            ),
            const SizedBox(height: 16),
            BaseButton(
              text: "View Downloads",
              onPressed: onActionPressed,
              backgroundColor: isDark ? const Color(0xFF333333) : Colors.white,
              textColor: errorTextColor,
              borderRadius: 8,
              // Adding a border to simulate the OutlinedButton look from before if desired, 
              // but BaseButton uses ElevatedButton. Let's make it look consistent.
            ),
          ],
        ),
      ),
    );
  }
}
