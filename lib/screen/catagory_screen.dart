import 'package:article_news/screen/econonmy/EconomyScreen.dart';
import 'package:article_news/screen/travel/TravelScreen.dart';
import 'package:article_news/screen/notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../provider/TextSizeProvider.dart'; // <-- global text size provider
import '../provider/ThemeProvider.dart';

import 'package:article_news/screen/English/englishScreen.dart';
import 'package:article_news/screen/entertainment/entertainmentScreen.dart';
import 'package:article_news/screen/latestScreen.dart';
import 'package:article_news/screen/politicsScreen.dart';
import 'package:article_news/screen/sportsWebScreen/sportsScreen.dart';
import 'package:article_news/screen/technology/technologyScreen.dart';

class CatagoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> categories = [
    {
      'title': 'POLITICS',
      'subtitle': '100+ Articles',
      'image': 'assets/images/politics.png',
      'screen': PoliticsScreen(),
    },
    {
      'title': 'SPORTS',
      'subtitle': '100+ Articles',
      'image': 'assets/images/sports.png',
      'screen': SportsScreen(),
    },
    {
      'title': 'ENTERTAINMENT',
      'subtitle': '50+ Articles',
      'image': 'assets/images/entertain.png',
      'screen': EntertainmentScreen(),
    },
    {
      'title': 'LITERATURE',
      'subtitle': '80+ Articles',
      'image': 'assets/images/literture.png',
      'screen': EnglishScreen(),
    },
    {
      'title': 'TECHNOLOGY',
      'subtitle': '100+ Articles',
      'image': 'assets/images/technology.png',
      'screen': TechnologyScreen(),
    },
    {
      'title': 'EDITORIAL',
      'subtitle': '60+ Articles',
      'image': 'assets/images/editoo.png',
      'screen': TravelScreen(),
    },
    {
      'title': 'ECONOMY',
      'subtitle': '90+ Articles',
      'image': 'assets/images/economy.png',
      'screen': EconomyScreen(),
    },
    {
      'title': 'WORLD',
      'subtitle': '120+ Articles',
      'image': 'assets/images/world.png',
      'screen': TrendingScreen(),
    },
  ];

  const CatagoryScreen({super.key});

  // --- REUSABLE ERROR WIDGET FOR NO INTERNET (Adapted for this context) ---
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
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color iconColor = isDark ? Colors.white : Colors.black87;
    final Color searchBarBg =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8);
    final Color searchHintColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color searchInputColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic BG
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar (Unchanged)
              Row(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: iconColor, // Dynamic Icon Color
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: searchBarBg, // Dynamic Search BG
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Icon(
                                Icons.search,
                                color: searchHintColor,
                              ), // Dynamic Icon Color
                            ),
                            Expanded(
                              child: TextField(
                                style: TextStyle(
                                  color: searchInputColor,
                                ), // Dynamic Input Text Color
                                decoration: InputDecoration(
                                  hintText: 'topic, media, or journalist',
                                  hintStyle: TextStyle(
                                    color:
                                        searchHintColor, // Dynamic Hint Color
                                    fontSize: 16,
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Title and Downloads Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Explore By Category',
                      style: TextStyle(
                        fontSize: textProvider.textSize + 2, // global text size
                        fontWeight: FontWeight.bold,
                        color: textColor, // Dynamic Title Color
                      ),
                    ),
                    // ADDED: Downloads Icon for consistent navigation access
                    IconButton(
                      icon: Icon(
                        Icons.download_for_offline_outlined,
                        color: iconColor,
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/downloads');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Category Grid (Unchanged)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: GridView.builder(
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.75,
                        ),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return buildCategoryCard(
                        context,
                        category['title'],
                        category['subtitle'],
                        category['image'],
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => category['screen'],
                            ),
                          );
                        },
                        textProvider.textSize, // pass global text size
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCategoryCard(
    BuildContext context,
    String title,
    String subtitle,
    String imagePath,
    VoidCallback onTap,
    double textSize, // <-- global text size
  ) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Positioned.fill(child: Image.asset(imagePath, fit: BoxFit.cover)),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      // Dark overlay ensures text is visible in both themes
                      Colors.black.withOpacity(0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Align(
              // The image is already centered vertically because the image is Positioned.fill
              // and the text column is aligned to the center.
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: textSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: textSize - 4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
