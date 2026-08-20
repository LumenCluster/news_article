import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../core/theme/app_colors.dart';
import '../politics/politicsScreen.dart';
import '../English/englishScreen.dart';
import '../econonmy/EconomyScreen.dart';
import '../entertainment/entertainmentScreen.dart';
import '../sports/sportsScreen.dart';
import '../technology/technologyScreen.dart';
import '../travel/TravelScreen.dart';
import '../trending/trending.dart';
import '../mind_power/mind_power_screen.dart';
import '../inspiration/inspiration_screen.dart';
import '../success_stories/success_stories_screen.dart';

class CatagoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> categories = [
    {
      'title': 'POLITICS',
      'subtitle': 'Articles',
      'image': 'assets/images/politics.png',
      'screen': const PoliticsScreen(),
    },
    {
      'title': 'SPORTS',
      'subtitle': 'Articles',
      'image': 'assets/images/sports.png',
      'screen': const SportsScreen(),
    },
    {
      'title': 'ENTERTAINMENT',
      'subtitle': 'Articles',
      'image': 'assets/images/entertain.png',
      'screen': const EntertainmentScreen(),
    },
    {
      'title': 'LITERATURE',
      'subtitle': 'Articles',
      'image': 'assets/images/literture.png',
      'screen': const EnglishScreen(),
    },
    {
      'title': 'TECHNOLOGY',
      'subtitle': 'Articles',
      'image': 'assets/images/technology.png',
      'screen': const TechnologyScreen(),
    },
    {
      'title': 'EDITORIAL',
      'subtitle': 'Articles',
      'image': 'assets/images/editoo.png',
      'screen': const TravelScreen(),
    },
    {
      'title': 'ECONOMY',
      'subtitle': 'Articles',
      'image': 'assets/images/economy.png',
      'screen': const EconomyScreen(),
    },
    {
      'title': 'WORLD',
      'subtitle': 'Articles',
      'image': 'assets/images/world.png',
      'screen': const TrendingScreen(),
    },
    {
      'title': 'MIND POWER',
      'subtitle': 'Articles',
      'image': 'assets/images/mind.png',
      'screen': const MindPowerScreen(),
    },
    {
      'title': 'INSPIRATION',
      'subtitle': 'Articles',
      'image': 'assets/images/insp.png',
      'screen': const InspirationScreen(),
    },
    {
      'title': 'SUCCESS STORIES',
      'subtitle': 'Articles',
      'image': 'assets/images/success.png',
      'screen': const SuccessStoriesScreen(),
    },
  ];

  CatagoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final Color bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final Color textColor = isDark ? AppColors.lightText : AppColors.darkText;
    final Color iconColor = isDark ? AppColors.lightText : Colors.black87;
    final Color searchBarBg = isDark ? AppColors.darkCard : AppColors.lightGreyBg;
    final Color searchHintColor = isDark ? Colors.grey[400]! : AppColors.greyText;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: iconColor,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: searchBarBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(Icons.search, color: searchHintColor),
                            ),
                            Expanded(
                              child: TextField(
                                style: TextStyle(color: isDark ? Colors.white : Colors.black),
                                decoration: InputDecoration(
                                  hintText: 'topic, media, or journalist',
                                  hintStyle: TextStyle(color: searchHintColor, fontSize: 16),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Explore By Category',
                      style: TextStyle(
                        fontSize: textProvider.textSize + 2,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.download_for_offline_outlined, color: iconColor),
                      onPressed: () => Navigator.pushNamed(context, '/downloads'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: GridView.builder(
                    itemCount: categories.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.75,
                    ),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return _CategoryCard(
                        title: category['title'],
                        subtitle: category['subtitle'],
                        imagePath: category['image'],
                        textSize: textProvider.textSize,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => category['screen']),
                          );
                        },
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
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final double textSize;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.textSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.category, size: 40, color: Colors.grey),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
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
            ),
          ],
        ),
      ),
    );
  }
}
