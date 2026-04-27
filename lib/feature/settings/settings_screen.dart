import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../main.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../core/widgets/DownloadHelper.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsScreen
    extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends State<SettingsScreen> {
  // Notification State
  bool breakingNews = false;
  bool personalizedAlerts = false;
  String appVersion =
      ""; // ← APP VERSION VARIABLE
  // Category List
  List<String> selectedCategories = [];
  final List<String> allCategories = [
    "POLITICS",
    "SPORTS",
    "ENTERTAINMENT",
    "LITERATURE",
    "TECHNOLOGY",
    "WORLD",
    "ECONOMY",
    "EDITORIAL",
  ];

  int offlineBytes = 0;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
    _loadPreferences(); // ← Load notification + category settings
    _loadStorageSize(); // ← Load offline storage on startup
  }

  Future<void>
  _loadPreferences() async {
    final prefs =
        await SharedPreferences.getInstance();
    setState(() {
      breakingNews =
          prefs.getBool(
            'breakingNews',
          ) ??
          false;
      personalizedAlerts =
          prefs.getBool(
            'personalizedAlerts',
          ) ??
          false;
      selectedCategories =
          prefs.getStringList(
            'selectedCategories',
          ) ??
          [];
    });

    // ⭐ NEW: Call update after loading to ensure FCM is in sync with saved state
    // This is crucial for initial setup and subsequent app loads.
    await _updateFirebaseTopics();
  }

  Future<void>
  _savePreferences() async {
    final prefs =
        await SharedPreferences.getInstance();

    await prefs.setBool(
      'breakingNews',
      breakingNews,
    );
    await prefs.setBool(
      'personalizedAlerts',
      personalizedAlerts,
    );
    await prefs.setStringList(
      'selectedCategories',
      selectedCategories,
    );

    // Update FCM topics
    await _updateFirebaseTopics();

    // ⭐ Handle Breaking News toggle: send/unregister token immediately
    final deviceId =
        await getUniqueDeviceId();
    final messaging =
        FirebaseMessaging.instance;

    if (breakingNews) {
      final fcmToken =
          await messaging.getToken();
      if (fcmToken != null) {
        registerTokenToBackend(
          deviceId,
          fcmToken,
        );
      }
    } else {
      // Unsubscribe from all topics
      for (String category
          in allCategories) {
        await messaging
            .unsubscribeFromTopic(
              category.toLowerCase(),
            );
      }
      // Optionally remove token from backend
      registerTokenToBackend(
        deviceId,
        "",
      );
    }

    // Notify parent screen
  }

  /// Subscribe/unsubscribe user to selected categories
  Future<void>
  _updateFirebaseTopics() async {
    FirebaseMessaging messaging =
        FirebaseMessaging.instance;

    for (String category
        in allCategories) {
      String topic =
          category.toLowerCase();

      final bool shouldSubscribe =
          personalizedAlerts &&
          selectedCategories.contains(
            category,
          );

      // if (shouldSubscribe) {
      //   await messaging.subscribeToTopic(topic);
      //   print("✅ Subscribed to: $topic");
      // } else {
      //   await messaging.unsubscribeFromTopic(topic);
      //   print("❌ Unsubscribed from: $topic");
      // }
    }
  }

  /// Load offline storage size
  Future<void>
  _loadStorageSize() async {
    final size =
        await DownloadHelper.getTotalOfflineSize();
    setState(() => offlineBytes = size);
  }

  Future<void> _loadAppVersion() async {
    final info =
        await PackageInfo.fromPlatform();

    setState(() {
      if (Platform.isAndroid) {
        appVersion = info.version;
      } else if (Platform.isIOS) {
        appVersion = info.version;
      } else {
        appVersion = info.version;
      }
    });
  }

  String formatBytes(int bytes) {
    if (bytes <= 0) return "0 MB";
    const double kb = 1024;
    const double mb = kb * 1024;
    return bytes < mb
        ? "${(bytes / kb).toStringAsFixed(2)} KB"
        : "${(bytes / mb).toStringAsFixed(2)} MB";
  }

  @override
  Widget build(BuildContext context) {
    final textProvider =
        Provider.of<TextSizeProvider>(
          context,
        );
    final themeProvider =
        Provider.of<ThemeProvider>(
          context,
        );

    final double textSize =
        textProvider.textSize;
    final bool isDark =
        themeProvider.isDarkMode;

    final Color bgColor =
        isDark
            ? const Color(0xFF121212)
            : Colors.white;
    final Color cardColor =
        isDark
            ? const Color(0xFF1E1E1E)
            : Colors.white;
    final Color textColor =
        isDark
            ? Colors.white
            : Colors.black;
    final Color subTextColor =
        isDark
            ? Colors.grey[400]!
            : Colors.grey;
    final Color borderColor =
        isDark
            ? Colors.grey[800]!
            : Colors.grey.shade300;
    final Color activeColor =
        const Color(0xFF4A90E2);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          "Settings",
          style: TextStyle(
            fontSize: textSize + 4,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        leading: BackButton(
          color: textColor,
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(
          16,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // ---------------- APPEARANCE ----------------
            sectionTitle(
              "Appearance",
              textSize,
              textColor,
            ),

            _settingTile(
              context:
                  context, // ✅ Add this
              title: "Dark Mode",
              subtitle: null,
              textSize: textSize,
              textColor: textColor,
              subTextColor:
                  subTextColor,
              cardColor: cardColor,
              borderColor: borderColor,
              trailing: Switch(
                value:
                    themeProvider
                        .isDarkMode,
                onChanged:
                    (
                      value,
                    ) => themeProvider
                        .toggleTheme(
                          value,
                        ),
              ),
            ),

            const SizedBox(height: 10),

            _textSizeCard(
              textProvider,
              textSize,
              cardColor,
              borderColor,
              textColor,
              subTextColor,
              isDark, // pass the current theme here
            ),

            const SizedBox(height: 20),

            // ---------------- OFFLINE DATA ----------------
            _offlineDataCard(
              textSize,
              cardColor,
              borderColor,
              textColor,
              subTextColor,
            ),

            const SizedBox(height: 20),

            // // ---------------- NOTIFICATIONS ----------------
            // Container(
            //   // 1. The Outer Container acts as the single "Card"
            //   decoration: BoxDecoration(
            //     color: cardColor,
            //     border: Border.all(color: borderColor),
            //     borderRadius: BorderRadius.circular(16), // Rounded corners
            //   ),
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     mainAxisSize: MainAxisSize.min,
            //     children: [
            //       // 2. The "Notifications" Header
            //       Padding(
            //         padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            //         child: Text(
            //           "Notifications",
            //           style: TextStyle(
            //             fontSize: textSize, // You might want this slightly larger/bolder
            //             fontWeight: FontWeight.w600,
            //             color: textColor,
            //           ),
            //         ),
            //       ),
            //
            //       // 3. First Switch Tile (Breaking News)
            //       // Breaking News
            //       // SwitchListTile(
            //       //   contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            //       //   activeColor: const Color(0xFF0075FF),
            //       //   title: Text(
            //       //     "Breaking News",
            //       //     style: TextStyle(
            //       //       fontSize: textSize,
            //       //       color: textColor,
            //       //       fontWeight: FontWeight.w500,
            //       //     ),
            //       //   ),
            //       //   subtitle: Text(
            //       //     "Get Notified About Important Updates",
            //       //     style: TextStyle(
            //       //       fontSize: textSize * 0.85,
            //       //       color: subTextColor,
            //       //     ),
            //       //   ),
            //       //   value: breakingNews,
            //       //   onChanged: (v) async {
            //       //     setState(() => breakingNews = v);
            //       //
            //       //     final prefs = await SharedPreferences.getInstance();
            //       //     await prefs.setBool('breakingNews', breakingNews);
            //       //
            //       //     final messaging = FirebaseMessaging.instance;
            //       //     final deviceId = await getUniqueDeviceId();
            //       //
            //       //     if (breakingNews) {
            //       //       // ✅ Register token when toggle is ON
            //       //       final fcmToken = await messaging.getToken();
            //       //       if (fcmToken != null) {
            //       //         registerTokenToBackend(deviceId, fcmToken);
            //       //       }
            //       //
            //       //       // Subscribe to personalized topics if alerts are ON
            //       //       if (personalizedAlerts) {
            //       //         for (String category in selectedCategories) {
            //       //           await messaging.subscribeToTopic(category.toLowerCase());
            //       //         }
            //       //       }
            //       //     } else {
            //       //       // ❌ Stop notifications when toggle is OFF
            //       //       // 1. Unsubscribe from all topics
            //       //       for (String category in allCategories) {
            //       //         await messaging.unsubscribeFromTopic(category.toLowerCase());
            //       //       }
            //       //       // 2. Remove token from backend
            //       //       registerTokenToBackend(deviceId, "");
            //       //       // 3. Optionally delete token locally to ensure no FCM delivery
            //       //       await messaging.deleteToken();
            //       //     }
            //       //
            //       //     // Notify parent screen that settings changed
            //       //     widget.onUpdated?.call();
            //       //   },
            //       // ),
            //
            //       Padding(
            //         padding: const EdgeInsets.symmetric(horizontal: 16),
            //         child: Divider(height: 1, thickness: 1, color: borderColor.withOpacity(0.5)),
            //       ),
            //
            //       // 5. Second Switch Tile (Personalized Alerts)
            //       SwitchListTile(
            //         contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            //         activeColor: const Color(0xFF0075FF),
            //         title: Text(
            //           "Personalized Alerts",
            //           style: TextStyle(
            //             fontSize: textSize,
            //             color: textColor,
            //             fontWeight: FontWeight.w500,
            //           ),
            //         ),
            //         subtitle: Text(
            //           "Based On Your Interests",
            //           style: TextStyle(
            //             fontSize: textSize * 0.85,
            //             color: subTextColor,
            //           ),
            //         ),
            //         value: personalizedAlerts,
            //         onChanged: (v) async {
            //           setState(() => personalizedAlerts = v);
            //           await _savePreferences(); // ✅ automatically updates FCM correctly
            //         },
            //       ),
            //
            //       // Bottom padding for spacing
            //       const SizedBox(height: 8),
            //     ],
            //   ),
            // ),
            // // ---------------- CATEGORY SELECTION ----------------
            // if (personalizedAlerts) ...[
            //   const SizedBox(height: 12),
            //   _categorySelector(
            //     textSize,
            //     cardColor,
            //     borderColor,
            //     textColor,
            //     subTextColor,
            //   ),
            // ],
            const SizedBox(height: 20),

            Container(
              decoration: BoxDecoration(
                color: cardColor,
                border: Border.all(
                  color: borderColor,
                ),
                borderRadius:
                    BorderRadius.circular(
                      16,
                    ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  // 1. Header Text
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(
                          16,
                          16,
                          16,
                          4,
                        ),
                    child: Text(
                      "Support And Legal",
                      style: TextStyle(
                        fontSize:
                            textSize,
                        fontWeight:
                            FontWeight
                                .w600,
                        color:
                            textColor,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),

                  // 2. Contact Support
                  ListTile(
                    // vertical: -4 is the maximum compaction for ListTile
                    visualDensity:
                        const VisualDensity(
                          horizontal: 0,
                          vertical: -4,
                        ),
                    dense: true,
                    minVerticalPadding:
                        0,
                    contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal:
                              16,
                        ),
                    title: Text(
                      "Contact Support",
                      style: TextStyle(
                        fontSize:
                            textSize,
                        color:
                            textColor,
                        fontWeight:
                            FontWeight
                                .w400,
                      ),
                    ),
                    onTap: () {
                      _showContactSupportDialog(
                        context,
                        textSize,
                        textColor,
                        cardColor,
                      );
                    },
                  ),

                  // 3. Privacy Policy
                  ListTile(
                    visualDensity:
                        const VisualDensity(
                          horizontal: 0,
                          vertical: -4,
                        ),
                    dense: true,
                    minVerticalPadding:
                        0,
                    contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal:
                              16,
                        ),
                    title: Text(
                      "Privacy Policy",
                      style: TextStyle(
                        fontSize:
                            textSize,
                        color:
                            textColor,
                        fontWeight:
                            FontWeight
                                .w400,
                      ),
                    ),
                    onTap:
                        _launchPrivacyPolicy,
                  ),

                  // Bottom padding
                  const SizedBox(
                    height: 12,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _appVersionCard(
              textSize,
              cardColor,
              borderColor,
              textColor,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showContactSupportDialog(
    BuildContext context,
    double textSize,
    Color textColor,
    Color cardColor,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor:
              cardColor, // ✔ theme-based background
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
                  12,
                ),
          ),

          title: Text(
            "Contact Support",
            style: TextStyle(
              fontSize: textSize + 2,
              fontWeight:
                  FontWeight.bold,
              color: textColor,
            ),
          ),

          content: Column(
            mainAxisSize:
                MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              Text(
                "If you need assistance, feel free to contact us:",
                style: TextStyle(
                  fontSize: textSize,
                  color: textColor,
                ),
              ),
              const SizedBox(
                height: 12,
              ),

              // Email
              Row(
                children: [
                  Icon(
                    Icons
                        .email_outlined,
                    size: 20,
                    color: textColor,
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Expanded(
                    child: Text(
                      "lumencluster@gmail.com",
                      style: TextStyle(
                        fontSize:
                            textSize,
                        color:
                            textColor,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 10,
              ),

              // Phone
              Row(
                children: [
                  Icon(
                    Icons
                        .phone_outlined,
                    size: 20,
                    color: textColor,
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Text(
                    "+447940935860",
                    style: TextStyle(
                      fontSize:
                          textSize,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed:
                  () =>
                      Navigator.of(
                        context,
                      ).pop(),
              child: Text(
                "Close",
                style: TextStyle(
                  fontSize: textSize,
                  color: textColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _launchPrivacyPolicy() async {
    final Uri url = Uri.parse(
      'https://sites.google.com/view/crescendo-news/home',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode:
            LaunchMode
                .externalApplication,
      );
    } else {
      print('Could not launch $url');
    }
  }

  Widget sectionTitle(
    String text,
    double size,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: size + 2,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _categorySelector(
    double textSize,
    Color cardColor,
    Color borderColor,
    Color textColor,
    Color subTextColor,
  ) {
    final bool isDark =
        Theme.of(context).brightness ==
        Brightness.dark;
    final Color activeColor =
        const Color(0xFF0075FF);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            "Select Topics to Follow:",
            style: TextStyle(
              fontSize: textSize,
              fontWeight:
                  FontWeight.w600,
              color: textColor,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                allCategories.map((
                  category,
                ) {
                  final bool
                  isSelected =
                      selectedCategories
                          .contains(
                            category,
                          );

                  return FilterChip(
                    label: Text(
                      category,
                      style: TextStyle(
                        fontSize:
                            textSize -
                            2,
                        color:
                            isSelected
                                ? Colors
                                    .white
                                : textColor,
                        fontWeight:
                            isSelected
                                ? FontWeight
                                    .bold
                                : FontWeight
                                    .normal,
                      ),
                    ),
                    selected:
                        isSelected,
                    selectedColor:
                        activeColor,
                    backgroundColor:
                        isDark
                            ? Colors
                                .grey[800]
                            : Colors
                                .grey[200],
                    checkmarkColor:
                        Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                            20,
                          ),
                      side: BorderSide(
                        color:
                            isSelected
                                ? Colors
                                    .transparent
                                : borderColor,
                      ),
                    ),

                    onSelected: (
                      bool selected,
                    ) {
                      setState(() {
                        if (selected) {
                          selectedCategories
                              .add(
                                category,
                              );
                        } else {
                          selectedCategories
                              .remove(
                                category,
                              );
                        }
                      });

                      _savePreferences(); // Save + update FCM topics
                    },
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _settingTile({
    required BuildContext context,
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
      padding:
          const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: textSize,
                    fontWeight:
                        FontWeight.w500,
                    color: textColor,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize:
                          textSize - 2,
                      color:
                          subTextColor,
                    ),
                  ),
              ],
            ),
          ),

          // 🔥 Apply color ONLY if the trailing widget is a Switch
          if (trailing is Switch)
            Switch(
              value: trailing.value,
              onChanged:
                  trailing.onChanged,
              //activeThumbColor: const Color(0xFF0075FF), // thumb color
              activeTrackColor:
                  const Color(
                    0xFF0075FF,
                  ).withOpacity(
                    0.4,
                  ), // track color
            )
          else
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
    Color subTextColor,
    bool
    isDark, // pass the current theme
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                "A",
                style: TextStyle(
                  fontSize: 12,
                  color: textColor,
                ),
              ),
              const Spacer(),
              Text(
                "A",
                style: TextStyle(
                  fontSize: 20,
                  color: textColor,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(
              context,
            ).copyWith(
              activeTrackColor:
                  isDark
                      ? Colors.white
                      : Colors.black,
              inactiveTrackColor:
                  (isDark
                      ? Colors.white54
                      : Colors.black26),
              thumbColor:
                  isDark
                      ? Colors.white
                      : Colors.black,
              overlayColor:
                  (isDark
                      ? Colors.white12
                      : Colors.black12),
              trackHeight: 4,
            ),
            child: Slider(
              value: textSize,
              min: 12,
              max: 23,
              onChanged:
                  (v) => provider
                      .updateSize(v),
            ),
          ),
          Text(
            "Current Size : ${textSize.toInt()}px",
            style: TextStyle(
              fontSize: 11,
              color: subTextColor,
            ),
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
    Color subTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // Title
          LayoutBuilder(
            builder: (
              context,
              constraints,
            ) {
              return Text(
                "Offline Data",
                style: TextStyle(
                  fontSize: textSize,
                  fontWeight:
                      FontWeight.bold,
                  color: textColor,
                ),
                maxLines: 1,
                overflow:
                    TextOverflow
                        .ellipsis,
              );
            },
          ),
          const SizedBox(height: 12),

          // Storage Info
          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,
            children: [
              Flexible(
                child: Text(
                  "Storage Used",
                  style: TextStyle(
                    fontSize:
                        textSize - 1,
                    color: subTextColor,
                  ),
                  maxLines: 1,
                  overflow:
                      TextOverflow
                          .ellipsis,
                ),
              ),
              Flexible(
                child: Text(
                  "${formatBytes(offlineBytes)} / 5 GB",
                  style: TextStyle(
                    fontSize: textSize,
                    fontWeight:
                        FontWeight.w600,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  textAlign:
                      TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Clear Data Button
          GestureDetector(
            onTap: () {
              _showClearDataDialog(
                context,
                textSize,
                textColor,
                subTextColor,
                cardColor,
                offlineBytes,
              );
            },
            child: Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(
                    vertical: 12,
                  ),
              decoration: BoxDecoration(
                color: const Color(
                  0xFFE54848,
                ),
                borderRadius:
                    BorderRadius.circular(
                      8,
                    ),
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                children: [
                  const Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(
                    width: 6,
                  ),
                  Flexible(
                    child: Text(
                      "Clear Saved Data",
                      style: TextStyle(
                        fontSize:
                            textSize,
                        color:
                            Colors
                                .white,
                        fontWeight:
                            FontWeight
                                .w600,
                      ),
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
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

  Future<void> _showClearDataDialog(
    BuildContext context,
    double textSize,
    Color textColor,
    Color subTextColor,
    Color cardColor,
    int offlineBytes,
  ) {
    final bool isDark =
        Theme.of(context).brightness ==
        Brightness.dark;

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor:
              isDark
                  ? const Color(
                    0xFF1E1E1E,
                  )
                  : cardColor,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
                  12,
                ),
          ),

          title: Text(
            "Clear Saved Content?",
            style: TextStyle(
              fontSize: textSize + 2,
              fontWeight:
                  FontWeight.w600,
              color:
                  isDark
                      ? Colors.white
                      : textColor,
            ),
          ),

          content: Text(
            "This will remove ${formatBytes(offlineBytes)} of offline data from your device. "
            "You can always re-download content later.",
            style: TextStyle(
              fontSize: textSize,
              color:
                  isDark
                      ? Colors.white70
                      : subTextColor,
            ),
          ),

          actions: [
            // Cancel Button
            TextButton(
              onPressed:
                  () =>
                      Navigator.of(
                        context,
                      ).pop(),
              child: Text(
                "Cancel",
                style: TextStyle(
                  fontSize: textSize,
                  color:
                      isDark
                          ? Colors.white
                          : textColor,
                ),
              ),
            ),

            // Clear Data Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark
                        ? const Color(
                          0xFF0A84FF,
                        )
                        : const Color(
                          0xFF007BFF,
                        ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                        8,
                      ),
                ),
                padding:
                    const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
              ),
              onPressed: () async {
                Navigator.of(
                  context,
                ).pop();

                await DownloadHelper.clearAllDownloads();
                await _loadStorageSize();
              },
              child: Text(
                "Clear Data",
                style: TextStyle(
                  fontSize: textSize,
                  color: Colors.white,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _listTile(
    String text,
    double textSize,
    Color cardColor,
    Color borderColor,
    Color textColor, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap, // ✔ Now tap works
      borderRadius:
          BorderRadius.circular(12),
      child: Container(
        padding:
            const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
        margin: const EdgeInsets.only(
          bottom: 10,
        ),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius:
              BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
          ),
        ),
        child: Row(
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: textSize,
                color: textColor,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: 12,
              color: textColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _appVersionCard(
    double textSize,
    Color cardColor,
    Color borderColor,
    Color textColor,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 16,
          ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(
            "App Version",
            style: TextStyle(
              fontSize: textSize,
              color: textColor,
            ),
          ),

          // Show "Loading..." until version is loaded
          Text(
            appVersion.isEmpty
                ? "Loading..."
                : appVersion,
            style: TextStyle(
              fontSize: textSize,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
