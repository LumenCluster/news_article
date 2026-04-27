import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../data/models/politics.dart';
import '../../data/repository/politics_repository.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../detail/detailScreen.dart'; // <-- import your provider

class PoliticsScreen extends StatefulWidget {
  const PoliticsScreen({super.key});

  @override
  _PoliticsScreenState createState() => _PoliticsScreenState();
}

class _PoliticsScreenState extends State<PoliticsScreen> {
  late Future<List<Politics>> _politicsFuture;
  List<Politics> _allArticles = [];
  List<Politics> _filteredArticles = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _politicsFuture = _fetchArticles();
    _searchController.addListener(_onSearchChanged);
  }

  Future<List<Politics>> _fetchArticles() async {
    try {
      final articles = await PoliticsRepository().getPolitics().timeout(
        const Duration(seconds: 15),
      );
      _allArticles = articles;
      _filteredArticles = articles;
      return articles;
    } on TimeoutException {
      throw Exception(
        "Request timed out. Please check your internet connection.",
      );
    } catch (e) {
      throw Exception("Failed to load articles: $e");
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredArticles =
          _allArticles.where((article) {
            return article.title.toLowerCase().contains(query) ||
                article.author.toLowerCase().contains(query) ||
                article.name.toLowerCase().contains(query);
          }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
              // Top bar
              Row(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: iconColor, // Dynamic Icon Color
                    ),
                    onPressed: () => Navigator.pop(context),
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
                                controller: _searchController,
                                style: TextStyle(
                                  color: searchInputColor,
                                ), // Dynamic Input Text Color
                                decoration: InputDecoration(
                                  hintText: 'topic, media, or journalist',
                                  hintStyle: TextStyle(
                                    color:
                                        searchHintColor, // Dynamic Hint Color
                                    fontSize: textProvider.textSize,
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

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  'Politics Articles',
                  style: TextStyle(
                    fontSize: textProvider.textSize + 2,
                    fontWeight: FontWeight.bold,
                    color: textColor, // Dynamic Title Color
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: FutureBuilder<List<Politics>>(
                  future: _politicsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(color: textColor),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${snapshot.error}',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: textProvider.textSize,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _politicsFuture = _fetchArticles(); // retry
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    isDark ? Colors.red.shade900 : Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(
                                "Retry",
                                style: TextStyle(
                                  fontSize: textProvider.textSize,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    } else if (_filteredArticles.isEmpty) {
                      return Center(
                        child: Text(
                          'No matching politics articles found.',
                          style: TextStyle(
                            fontSize: textProvider.textSize,
                            color: textColor,
                          ),
                        ),
                      );
                    } else {
                      return PoliticsList(
                        articles: _filteredArticles,
                        textSize: textProvider.textSize,
                        isDarkMode: isDark,
                      ); // Pass dark mode state
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PoliticsList extends StatelessWidget {
  final List<Politics> articles;
  final double textSize;
  final bool isDarkMode; // Add this parameter

  const PoliticsList({
    super.key,
    required this.articles,
    required this.textSize,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    // Define Dynamic Colors for the list items
    final Color titleColor = isDarkMode ? Colors.white : Colors.black;
    final Color subTextColor = isDarkMode ? Colors.grey[400]! : Colors.grey;
    final Color dividerColor =
        isDarkMode ? Colors.grey[800]! : Colors.grey.shade300;

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      shrinkWrap: false,
      itemCount: articles.length,
      separatorBuilder:
          (_, __) => Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: dividerColor, // Dynamic Divider Color
          ),
      itemBuilder: (context, index) {
        final article = articles[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailTechPage(articleId: article.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              // Change to center to vertically align the image and text block
              crossAxisAlignment:
                  CrossAxisAlignment
                      .center, // <--- CHANGE FOR VERTICAL ALIGNMENT
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    article.imageUrl,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (context, error, stackTrace) => Container(
                          width: 90,
                          height: 90,
                          color:
                              isDarkMode
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade200, // Dynamic Error BG
                          child: Icon(
                            Icons.broken_image,
                            size: 40,
                            color: subTextColor,
                          ), // Dynamic Error Icon
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category
                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 6,
                            color: subTextColor,
                          ), // Dynamic Dot Color
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              article.name,
                              style: TextStyle(
                                fontSize: textSize - 4,
                                color: subTextColor, // Dynamic Subtext Color
                                fontWeight: FontWeight.w500,
                                fontFamily: "Bricolage_Grotesque",
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Title
                      Text(
                        article.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: textSize,
                          fontFamily: "Bricolage_Grotesque",
                          decoration: TextDecoration.underline,
                          color: titleColor, // Dynamic Title Color
                          decorationColor:
                              titleColor, // Dynamic Underline Color
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Author & Date
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'By ${article.author}',
                              style: TextStyle(
                                fontSize: textSize - 2,
                                color: subTextColor, // Dynamic Subtext Color
                                fontFamily: "Bricolage_Grotesque",
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            _formatDate(
                              DateTime.fromMillisecondsSinceEpoch(
                                article.createdAt,
                              ),
                            ),
                            style: TextStyle(
                              fontSize: textSize - 2,
                              color: subTextColor, // Dynamic Subtext Color
                              fontFamily: "Bricolage_Grotesque",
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
      },
    );
  }

  static String _formatDate(DateTime date) =>
      "${_monthName(date.month)} ${date.day}, ${date.year}";

  static String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
