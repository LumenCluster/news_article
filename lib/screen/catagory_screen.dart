import 'package:article_news/screen/englishScreen.dart';
import 'package:article_news/screen/entertainmentScreen.dart';
import 'package:article_news/screen/latestScreen.dart';
import 'package:article_news/screen/politicsScreen.dart';
import 'package:article_news/screen/sportsScreen.dart';
import 'package:article_news/screen/technologyScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Dummy PoliticsScreen for navigation


class CatagoryScreen extends StatelessWidget {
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
              // Top bar: back button + search field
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

              // Explore by category title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Explore By Category',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Category grid
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      children: [
                        buildCategoryCard(
                          'POLITICS',
                          '100+ Articles',
                          'assets/images/politics.png',
                              () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => PoliticsScreen()),
                            );
                          },
                        ),
                        buildCategoryCard(
                          'SPORTS',
                          '100+ Articles',
                          'assets/images/sports.png',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => SportsScreen()),
                                );

                              },
                        ),
                        buildCategoryCard(
                          'TECHNOLOGY',
                          '100+ Articles',
                          'assets/images/technology.png',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => TechnologyScreen()),
                                );

                              },
                        ),
                        buildCategoryCard(
                          'TECHNOLOGY',
                          '100+ Articles',
                          'assets/images/technology.png',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => EntertainmentScreen()),
                                );
                              },
                        ),
                        buildCategoryCard(
                          'TECHNOLOGY',
                          '100+ Articles',
                          'assets/images/technology.png',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => LatestScreen()),
                                );
                              },
                        ),
                        buildCategoryCard(
                          'TECHNOLOGY',
                          '100+ Articles',
                          'assets/images/technology.png',
                              () {

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => EnglishScreen()),
                                );
                              },
                        ),
                      ],
                    ),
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
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withOpacity(0.5),
                Colors.transparent,
              ],
            ),
          ),
          child: Center(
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
        ),
      ),
    );
  }
}
