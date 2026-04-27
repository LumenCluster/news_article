import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../../data/models/technology.dart';
import '../../data/repository/TechnologyRepository.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../feature/detail/detailScreen.dart';

class TechnologyScreen extends StatefulWidget {
  const TechnologyScreen({super.key});

  @override
  _TechnologyScreenState createState() => _TechnologyScreenState();
}

class _TechnologyScreenState extends State<TechnologyScreen> {
  late Future<List<Technology>> _technologyFuture;
  List<Technology> _allArticles = [];
  List<Technology> _filteredArticles = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _technologyFuture = _fetchArticles();
    _searchController.addListener(_onSearchChanged);
  }

  Future<List<Technology>> _fetchArticles() async {
    final articles = await TechnologyRepository().getTechnologies();
    _allArticles = articles;
    _filteredArticles = articles;
    return articles;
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
    // Access ThemeProvider
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    // Define Dynamic Colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color iconColor = isDark ? Colors.white : Colors.black87;
    final Color searchBarBg =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8);
    final Color searchHintColor = isDark ? Colors.grey[400]! : Colors.grey;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic BG
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar (Remains the same)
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
                                  fontSize: textProvider.textSize,
                                  color: textColor, // Input text color
                                ),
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

              // Section title (Remains the same)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  'Technology Articles',
                  style: TextStyle(
                    fontSize: textProvider.textSize + 2,
                    fontWeight: FontWeight.bold,
                    color: textColor, // Dynamic Title Color
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Articles list
              Expanded(
                child: FutureBuilder<List<Technology>>(
                  future: _technologyFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      // MODIFIED: Show custom error placeholder on failed fetch
                      return _buildErrorPlaceholder(
                        isDark,
                        textProvider.textSize,
                        context,
                      );
                    } else if (_filteredArticles.isEmpty) {
                      return Center(
                        child: Text(
                          'No matching technology articles found.',
                          style: TextStyle(
                            fontSize: textProvider.textSize,
                            color: textColor, // Dynamic text
                          ),
                        ),
                      );
                    } else {
                      return TechnologyList(
                        articles: _filteredArticles,
                        textSize: textProvider.textSize,
                        isDarkMode: isDark, // Pass dark mode state
                      );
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

// ----------------------------
// TECHNOLOGY ARTICLE LIST (Remains the same)
// ----------------------------
class TechnologyList extends StatelessWidget {
  final List<Technology> articles;
  final double textSize;
  final bool isDarkMode; // Add this parameter

  const TechnologyList({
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
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: article.imageUrl,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                    placeholder:
                        (context, url) => Container(
                          width: 90,
                          height: 90,
                          color:
                              isDarkMode
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade200,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                subTextColor,
                              ),
                            ),
                          ),
                        ),
                    errorWidget:
                        (context, url, error) => Container(
                          // Use a dynamic color container if asset is missing
                          width: 90,
                          height: 90,
                          color:
                              isDarkMode
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade300,
                          child: Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 40,
                              color: subTextColor,
                            ),
                          ),
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                // Flexible text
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
                          decoration: TextDecoration.underline,
                          color: titleColor, // Dynamic Title Color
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

  static String _formatDate(DateTime date) {
    return "${_monthName(date.month)} ${date.day}, ${date.year}";
  }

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
