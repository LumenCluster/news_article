import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../provider/TextSizeProvider.dart';
// Import your ThemeProvider here
import '../provider/ThemeProvider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Removed local 'bool darkMode' state. We use Provider now.
  bool breakingNews = false;
  bool personalizedAlerts = false;

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    final double textSize = textProvider.textSize;
    final bool isDark = themeProvider.isDarkMode;

    // Dynamic Colors based on theme
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color borderColor = isDark ? Colors.grey[800]! : Colors.grey.shade300;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic background
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          "Settings",
          style: TextStyle(
            fontSize: textSize + 4,
            fontWeight: FontWeight.w600,
            color: textColor, // Dynamic text color
          ),
        ),
        leading: BackButton(color: textColor),
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------- APPEARANCE -----------
            Text(
              "Appearance",
              style: TextStyle(
                  fontSize: textSize + 2,
                  fontWeight: FontWeight.bold,
                  color: textColor),
            ),
            const SizedBox(height: 12),

            // Dark Mode Switch
            _settingTile(
              title: "Dark Mode",
              textSize: textSize,
              textColor: textColor,
              subTextColor: subTextColor,
              cardColor: cardColor,
              borderColor: borderColor,
              trailing: Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              ),
            ),

            const SizedBox(height: 10),

            _textSizeCard(textProvider, textSize, cardColor, borderColor, textColor, subTextColor),

            const SizedBox(height: 20),
            // ----------- OFFLINE DATA -----------
            Text(
              "Offline Data",
              style: TextStyle(
                  fontSize: textSize + 2,
                  fontWeight: FontWeight.bold,
                  color: textColor),
            ),
            const SizedBox(height: 12),
            _offlineDataCard(textSize, cardColor, borderColor, textColor, subTextColor),

            const SizedBox(height: 20),
            // ----------- NOTIFICATIONS ----------
            Text(
              "Notifications",
              style: TextStyle(
                  fontSize: textSize + 2,
                  fontWeight: FontWeight.bold,
                  color: textColor),
            ),
            const SizedBox(height: 12),
            _settingTile(
              title: "Breaking News",
              subtitle: "Get Notified About Important Updates",
              textSize: textSize,
              textColor: textColor,
              subTextColor: subTextColor,
              cardColor: cardColor,
              borderColor: borderColor,
              trailing: Switch(
                value: breakingNews,
                onChanged: (v) => setState(() => breakingNews = v),
              ),
            ),
            const SizedBox(height: 10),
            _settingTile(
              title: "Personalized Alerts",
              subtitle: "Based On Your Interests",
              textSize: textSize,
              textColor: textColor,
              subTextColor: subTextColor,
              cardColor: cardColor,
              borderColor: borderColor,
              trailing: Switch(
                value: personalizedAlerts,
                onChanged: (v) => setState(() => personalizedAlerts = v),
              ),
            ),
            const SizedBox(height: 20),
            // ----------- SUPPORT ----------
            Text(
              "Support And Legal",
              style: TextStyle(
                  fontSize: textSize + 2,
                  fontWeight: FontWeight.bold,
                  color: textColor),
            ),
            const SizedBox(height: 12),
            _listTile("Contact Support", textSize, cardColor, borderColor, textColor),
            _listTile("Privacy Policy", textSize, cardColor, borderColor, textColor),
            const SizedBox(height: 20),
            // ----------- APP VERSION ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("App Version", style: TextStyle(fontSize: textSize, color: textColor)),
                  Text("1.0", style: TextStyle(fontSize: textSize, color: textColor)),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ---------------- REUSABLE WIDGETS -------------------

  Widget _settingTile({
    required String title,
    String? subtitle,
    required Widget trailing,
    required double textSize,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                      fontSize: textSize,
                      fontWeight: FontWeight.w500,
                      color: textColor),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: textSize - 2, color: subTextColor),
                  )
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _textSizeCard(
      TextSizeProvider provider,
      double textSize,
      Color cardColor,
      Color borderColor,
      Color textColor,
      Color subTextColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text("A", style: TextStyle(fontSize: 12, color: textColor)),
              Spacer(),
              Text("A", style: TextStyle(fontSize: 20, color: textColor)),
            ],
          ),
          Slider(
            value: textSize,
            min: 12,
            max: 28,
            onChanged: (v) => provider.updateSize(v),
          ),
          Text(
            "Current Size : ${textSize.toInt()}px",
            style: TextStyle(fontSize: 11, color: subTextColor),
          ),
        ],
      ),
    );
  }

  Widget _offlineDataCard(
      double textSize,
      Color cardColor,
      Color borderColor,
      Color textColor,
      Color subTextColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Storage Used",
              style: TextStyle(fontSize: textSize - 2, color: subTextColor)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: LinearProgressIndicator(
                  value: 0.3,
                  minHeight: 6,
                ),
              ),
              const SizedBox(width: 8),
              Text("0.30 / 5.0GB",
                  style: TextStyle(fontSize: textSize, color: textColor)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEC4848),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    "assets/icons/delete.svg",
                    width: 16,
                    height: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Clear Stored Data",
                    style: TextStyle(
                      fontSize: textSize,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listTile(String text, double textSize, Color cardColor,
      Color borderColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Text(text, style: TextStyle(fontSize: textSize, color: textColor)),
          const Spacer(),
          Icon(Icons.arrow_forward_ios, size: 12, color: textColor),
        ],
      ),
    );
  }
}