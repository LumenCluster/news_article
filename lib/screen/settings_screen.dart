import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../provider/TextSizeProvider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool darkMode = false;
  bool breakingNews = false;
  bool personalizedAlerts = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Settings",
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        leading: const BackButton(color: Colors.black),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ----------- APPEARANCE -----------
            Text(
              "Appearance",
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _settingTile(
              title: "Dark Mode",
              trailing: Switch(
                value: darkMode,
                onChanged: (v) => setState(() => darkMode = v),
              ),
            ),

            const SizedBox(height: 10),

            _textSizeCard(),

            const SizedBox(height: 20),

            // ----------- OFFLINE DATA -----------
            Text(
              "Offline Data",
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _offlineDataCard(),

            const SizedBox(height: 20),

            // ----------- NOTIFICATIONS ----------
            Text(
              "Notifications",
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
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

            // ----------- SUPPORT ----------
            Text(
              "Support And Legal",
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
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
                children: [
                  Text("App Version", style: textTheme.bodyMedium),
                  Text("1.0", style: textTheme.bodyMedium),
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
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w500)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: textTheme.bodySmall?.copyWith(color: Colors.grey),
                  )
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  // TEXT SIZE CARD — (NO CHANGE NEEDED)
  Widget _textSizeCard() {
    final provider = Provider.of<TextSizeProvider>(context);
    double textSize = provider.textSize;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Row(
            children: const [
              Text("A", style: TextStyle(fontSize: 12)),
              Spacer(),
              Text("A", style: TextStyle(fontSize: 20)),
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
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // OFFLINE DATA CARD
  Widget _offlineDataCard() {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Storage Used",
              style: textTheme.bodySmall?.copyWith(color: Colors.grey)),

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
              Text("0.30 / 5.0GB", style: textTheme.bodyMedium),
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
                    style: textTheme.bodyMedium?.copyWith(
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
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Text(text, style: textTheme.bodyMedium),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
        ],
      ),
    );
  }
}
