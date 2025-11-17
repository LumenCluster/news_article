import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool darkMode = false;
  double textSize = 16;
  bool breakingNews = false;
  bool personalizedAlerts = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Settings",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: const BackButton(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ----------- APPEARANCE -----------
            const Text(
              "Appearance",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Dark Mode Toggle
            _settingTile(
              title: "Dark Mode",
              trailing: Switch(
                value: darkMode,
                onChanged: (v) => setState(() => darkMode = v),
              ),
            ),
            const SizedBox(height: 10),

            // Text Size
            _textSizeCard(),

            const SizedBox(height: 20),

            // ----------- OFFLINE DATA -----------
            const Text(
              "Offline Data",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _offlineDataCard(),

            const SizedBox(height: 20),

            // ----------- NOTIFICATIONS ----------
            const Text(
              "Notifications",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _settingTile(
              title: "Breaking News",
              subtitle: "Get Notified About Important Updates",
              trailing: Switch(
                value: breakingNews,
                onChanged: (v) => setState(() => breakingNews = v),
              ),
            ),

            const SizedBox(height: 10),

            _settingTile(
              title: "Personalized Alerts",
              subtitle: "Based On Your Interests",
              trailing: Switch(
                value: personalizedAlerts,
                onChanged: (v) => setState(() => personalizedAlerts = v),
              ),
            ),

            const SizedBox(height: 20),

            // ----------- SUPPORT & LEGAL ----------
            const Text(
              "Support And Legal",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _listTile("Contact Support"),
            _listTile("Privacy Policy"),

            const SizedBox(height: 20),

            // ----------- APP VERSION ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("App Version"),
                  Text("1.0"),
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
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  )
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  // TEXT SIZE CARD
  Widget _textSizeCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: const [
              Text("A", style: TextStyle(fontSize: 14)),
              Spacer(),
              Text("A", style: TextStyle(fontSize: 24)),
            ],
          ),
          Slider(
            value: textSize,
            min: 12,
            max: 28,
            onChanged: (v) => setState(() => textSize = v),
          ),
          Text(
            "Current Size : ${textSize.toInt()}px",
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // OFFLINE DATA CARD
  Widget _offlineDataCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Storage Used",
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),

          const SizedBox(height: 8),

          // STORAGE PROGRESS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Expanded(
                child: LinearProgressIndicator(
                  value: 0.3,
                  minHeight: 6,
                ),
              ),
              SizedBox(width: 8),
              Text("0.30 / 5.0GB"),
            ],
          ),

          const SizedBox(height: 16),

          // CLEAR DOWNLOADS BUTTON
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    "assets/icons/delete.svg",
                    width: 18,
                    height: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Clear Stored Data",
                    style: TextStyle(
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

  // BASIC LIST ITEM
  Widget _listTile(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(text, style: const TextStyle(fontSize: 15)),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }
}
