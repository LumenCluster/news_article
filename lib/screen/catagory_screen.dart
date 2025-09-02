import 'package:article_news/screen/econonmy/EconomyScreen.dart';
import 'package:article_news/screen/travel/TravelScreen.dart';
import 'package:article_news/screen/notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
    // {
    //   'title': 'BUSINESS',
    //   'subtitle': '70+ Articles',
    //   'image': 'assets/images/business.png',
    //   'screen': LatestScreen(),
    // },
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
    // {
    //   'title': 'SCIENCE',
    //   'subtitle': '40+ Articles',
    //   'image': 'assets/images/science.png',
    //   'screen': EnglishScreen(),
    // },
    {
      'title': 'WORLD',
      'subtitle': '120+ Articles',
      'image': 'assets/images/world.png',
      'screen': TrendingScreen(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: Colors.black87,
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
                          color: const Color(0xFFF6F5F8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(Icons.search, color: Colors.grey),
                            ),
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'topic, media, or journalist',
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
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

              // Title
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  'Explore By Category',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Category Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: GridView.builder(
                    itemCount: categories.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.75, // Adjust for height
                    ),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return buildCategoryCard(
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
      String title,
      String subtitle,
      String imagePath,
      VoidCallback onTap,
      ) {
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
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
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
