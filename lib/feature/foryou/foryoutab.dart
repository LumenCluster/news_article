import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../core/theme/ThemeProvider.dart';

import '../../data/repository/EconomyRepository.dart';
import '../../data/repository/SportsRepository.dart';
import '../../data/repository/TechnologyRepository.dart';
import '../../data/repository/entertainment_repository.dart';
import '../../data/repository/politics_repository.dart';
import '../../data/repository/travel_repository.dart';
import '../../data/repository/trending_news_repository.dart';
import '../../feature/detail/detailScreen.dart';

class ForYouTabScreen extends StatefulWidget {
  const ForYouTabScreen({super.key});

  @override
  State<ForYouTabScreen> createState() => _ForYouTabScreenState();
}

class _ForYouTabScreenState extends State<ForYouTabScreen> {
  late Future<List<dynamic>> _forYouFuture;

  @override
  void initState() {
    super.initState();
    _forYouFuture = _fetchForYouArticles();
  }

  Future<List<String>> _getSelectedCategories() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('user_categories') ?? [];
  }

  Future<List<dynamic>> _fetchForYouArticles() async {
    final categories = await _getSelectedCategories();
    List<dynamic> allArticles = [];

    for (final category in categories) {
      switch (category) {
        case 'sports':
          allArticles.addAll(await SportsRepository().getSports());
          break;
        case 'technology':
          allArticles.addAll(await TechnologyRepository().getTechnologies());
          break;
        case 'politics':
          allArticles.addAll(await PoliticsRepository().getPolitics());
          break;
        case 'entertainment':
          allArticles.addAll(await EntertainmentRepository().getEntertainment());
          break;
        case 'editorial':
          allArticles.addAll(await TravelRepository().getTravelArticles());
          break;
        case 'economy':
          allArticles.addAll(await EconomyRepository().getEconomyArticles());
          break;
        case 'world':
          allArticles.addAll(await TrendingNewsRepository().getTrendingNews());
          break;
      }
    }

    allArticles.shuffle(Random());
    return allArticles;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final textSize = Provider.of<TextSizeProvider>(context).textSize;

    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text(
          "For You",
          style: TextStyle(
            fontSize: textSize + 4,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        leading: BackButton(color: textColor),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: _forYouFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _errorState(isDark, textSize);
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No articles found',
                style: TextStyle(
                  fontSize: textSize,
                  color: textColor,
                ),
              ),
            );
          }

          final articles = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _forYouFuture = _fetchForYouArticles();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: articles.length,
              itemBuilder: (context, index) {
                return _ForYouCard(
                  article: articles[index],
                  isDarkMode: isDark,
                  textSize: textSize,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _errorState(bool isDark, double textSize) {
    return Center(
      child: Text(
        'Failed to load articles',
        style: TextStyle(
          fontSize: textSize,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}

class _ForYouCard extends StatelessWidget {
  final dynamic article;
  final bool isDarkMode;
  final double textSize;

  const _ForYouCard({
    required this.article,
    required this.isDarkMode,
    required this.textSize,
  });

  String _getFormattedDate(dynamic createdAt) {
    if (createdAt == null) return 'Unknown date';
    if (createdAt is DateTime) return _formatDate(createdAt);
    if (createdAt is int) {
      return _formatDate(
        DateTime.fromMillisecondsSinceEpoch(createdAt),
      );
    }
    return 'Unknown date';
  }

  static String _formatDate(DateTime date) =>
      "${_monthName(date.month)} ${date.day}, ${date.year}";

  static String _monthName(int month) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final tagBg = isDarkMode ? Colors.grey[800] : Colors.white;
    final tagText = isDarkMode ? Colors.white : Colors.black;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailTechPage(articleId: article.id),
          ),
        );
      },
      child: Container(
        height: 320,
        margin: const EdgeInsets.only(bottom: 16),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: article.imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                const Center(child: CircularProgressIndicator()),
                errorWidget: (_, __, ___) =>
                    Image.asset('assets/images/default_image.png'),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.black.withOpacity(0.45),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tagBg,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_fire_department,
                            color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'For You',
                          style: TextStyle(
                            fontSize: textSize - 2,
                            fontWeight: FontWeight.bold,
                            color: tagText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    article.name,
                    style: TextStyle(
                      fontSize: textSize - 2,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: textSize + 2,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'By ${article.author}',
                        style: TextStyle(
                          fontSize: textSize - 2,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        _getFormattedDate(article.createdAt),
                        style: TextStyle(
                          fontSize: textSize - 4,
                          color: Colors.white70,
                        ),
                      ),
                    ],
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
