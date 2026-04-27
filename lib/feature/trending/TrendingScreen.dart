import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../data/models/Notification.dart';
import '../../data/repository/NotificationRepository.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart'; // Global text size provider

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<List<NotificationModel>> _notificationFuture;
  int _newArticlesToday = 0;

  @override
  void initState() {
    super.initState();
    _notificationFuture = _loadNotifications();
  }

  Future<List<NotificationModel>> _loadNotifications() async {
    final notifications =
        await NotificationRepository().getNotificationArticles();
    // Assuming n.createdAt is in milliseconds since epoch based on usage in _formatTimeAgo
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final newArticles =
        notifications.where((n) {
          // Corrected to handle milliseconds/seconds ambiguity. Assuming the repository handles the conversion if necessary,
          // but sticking to milliseconds check based on how it's used later.
          final createdAt = DateTime.fromMillisecondsSinceEpoch(n.createdAt);
          return createdAt.isAfter(startOfDay);
        }).toList();

    setState(() {
      _newArticlesToday = newArticles.length;
    });

    return notifications;
  }

  void _navigateBasedOnName(String name) {
    switch (name) {
      case 'Technology':
        Navigator.pushNamed(context, '/science');
        break;
      case 'Sports':
        Navigator.pushNamed(context, '/sports');
        break;
      case 'Economy':
        Navigator.pushNamed(context, '/economy');
        break;
      case 'Editorial':
        Navigator.pushNamed(context, '/travel');
        break;
      case 'Bookmark':
        Navigator.pushNamed(context, '/saved');
        break;
      case 'English':
        Navigator.pushNamed(context, '/english');
        break;
      case 'Entertainment':
        Navigator.pushNamed(context, '/entertainment');
        break;
      case 'Politics':
        Navigator.pushNamed(context, '/politics');
        break;
      case 'Notifications':
        Navigator.pushNamed(context, '/notification');
        break;
      case 'Home':
        Navigator.pushNamed(context, '/home');
        break;
      default:
        print('Unknown category: $name');
    }
  }

  String _formatTimeAgo(int createdAtMillis) {
    final createdAt = DateTime.fromMillisecondsSinceEpoch(createdAtMillis);
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) {
      return 'posted ${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return 'posted ${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return 'posted ${difference.inHours}h ago';
    } else {
      return 'posted ${difference.inDays}d ago';
    }
  }

  // --- REUSABLE ERROR WIDGET FOR NO INTERNET ---
  Widget _buildErrorPlaceholder(
    bool isDark,
    double textSize,
    BuildContext context,
  ) {
    // Define Dynamic Colors for the error placeholder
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
            OutlinedButton(
              onPressed: () {
                // Navigate using the provided named route
                Navigator.pushNamed(context, '/downloads');
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: isDark ? Colors.white30 : Colors.black26,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "View Downloads",
                style: TextStyle(color: errorTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ---------------------------------------------

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    // Define Dynamic Colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color appBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color iconColor = isDark ? Colors.white : Colors.black87;
    final Color cardBgColor =
        isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF2F2F2);
    final Color cardShadowColor = isDark ? Colors.black : Colors.black54;
    final Color detailTextColor =
        isDark ? const Color(0xFFAAAAAA) : const Color(0xFF6C6C6C);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: AppBar(
          backgroundColor: appBarColor, // Dynamic AppBar BG
          elevation: 0,
          automaticallyImplyLeading: false,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: iconColor, // Dynamic Icon Color
                    ),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _newArticlesToday > 0
                        ? '$_newArticlesToday new articles posted'
                        : 'No new articles posted',
                    style: TextStyle(
                      color: textColor, // Dynamic Text Color
                      fontSize: textProvider.textSize,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Container(
        color: bgColor, // Dynamic Body BG
        child: FutureBuilder<List<NotificationModel>>(
          future: _notificationFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator(color: textColor));
            } else if (snapshot.hasError) {
              // MODIFIED: Show custom error placeholder on failed fetch
              return _buildErrorPlaceholder(
                isDark,
                textProvider.textSize,
                context,
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Text(
                  'No notifications found.',
                  style: TextStyle(
                    fontSize: textProvider.textSize,
                    color: textColor,
                  ),
                ),
              );
            } else {
              final notifications = snapshot.data!;
              return ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 6.0,
                    ),
                    child: InkWell(
                      onTap: () => _navigateBasedOnName(notification.name),
                      child: Card(
                        color: cardBgColor, // Dynamic Card BG
                        elevation: 2,
                        shadowColor: cardShadowColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            // Ensure vertical centering
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.0),
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: Image.network(
                                    notification.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) => Center(
                                          child: Icon(
                                            Icons.broken_image,
                                            size: 60,
                                            color: detailTextColor,
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 8,
                                          color: detailTextColor,
                                        ), // Dynamic Detail Color
                                        const SizedBox(width: 4),
                                        Text(
                                          notification.name,
                                          style: TextStyle(
                                            fontSize: textProvider.textSize - 4,
                                            color:
                                                detailTextColor, // Dynamic Detail Color
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          _formatTimeAgo(
                                            notification.createdAt,
                                          ),
                                          style: TextStyle(
                                            fontSize: textProvider.textSize - 6,
                                            color:
                                                detailTextColor, // Dynamic Detail Color
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      notification.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: textProvider.textSize,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.underline,
                                        color: textColor, // Dynamic Text Color
                                        decorationColor:
                                            textColor, // Ensure underline matches text color
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'By ${notification.author}',
                                      style: TextStyle(
                                        fontSize: textProvider.textSize - 2,
                                        color:
                                            detailTextColor, // Dynamic Detail Color
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
