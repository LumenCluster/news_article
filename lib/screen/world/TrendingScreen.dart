import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../model/Notification.dart';
import '../../repository/NotificationRepository.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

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
    final notifications = await NotificationRepository().getNotificationArticles();
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final newArticles = notifications.where((n) {
      final createdAt = DateTime.fromMillisecondsSinceEpoch(n.createdAt * 1000);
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


  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: Colors.black87,
                    ),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero, // remove extra padding
                    constraints: const BoxConstraints(), // compact size
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _newArticlesToday > 0
                        ? '$_newArticlesToday new articles posted'
                        : 'No new articles posted',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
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
        color: Colors.white,
        child: FutureBuilder<List<NotificationModel>>(
          future: _notificationFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}'),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text('No notifications found.'),
              );
            } else {
              final notifications = snapshot.data!;
              return ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                    child: InkWell(
                      onTap: () => _navigateBasedOnName(notification.name),
                      child: Card(
                        color: const Color(0xFFF2F2F2),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child:
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center, // was start
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.0),
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: Image.network(
                                    notification.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const Center(
                                      child: Icon(
                                        Icons.broken_image,
                                        size: 60, // smaller so it can center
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
                                        const Icon(Icons.circle, size: 8, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(
                                          notification.name,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6C6C6C),
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          _formatTimeAgo(notification.createdAt),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Color(0xFF6C6C6C),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      notification.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'By ${notification.author}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6C6C6C),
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
