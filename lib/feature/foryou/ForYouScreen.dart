import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';

// Import your providers and repositories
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


class ForYouScreen extends StatefulWidget {
  const ForYouScreen({super.key});

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> {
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

          // Calculate total items including ads (1 ad for every 4 articles)
          final int adFrequency = 4;
          final int totalItems = articles.length + (articles.length ~/ adFrequency);

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _forYouFuture = _fetchForYouArticles();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: totalItems,
              itemBuilder: (context, index) {


                // Adjust the index to get the correct article data
                final int articleIndex = index - (index ~/ (adFrequency + 1));

                if (articleIndex >= articles.length) {
                  return const SizedBox.shrink();
                }

                return _ForYouCard(
                  article: articles[articleIndex],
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

  // ... (keep your existing _getFormattedDate, _formatDate, and _monthName methods)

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
        height: 220,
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tagBg,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_fire_department, color: Colors.orange, size: 16),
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
                    style: TextStyle(fontSize: textSize - 2, color: Colors.white70),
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
                        style: TextStyle(fontSize: textSize - 2, color: Colors.white70),
                      ),
                      Text(
                        "Today", // Simplified for brevity, use your date formatter here
                        style: TextStyle(fontSize: textSize - 4, color: Colors.white70),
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