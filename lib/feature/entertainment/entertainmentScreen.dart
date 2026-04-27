import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../data/models/Entertainment.dart';
import '../../data/repository/entertainment_repository.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../feature/detail/detailScreen.dart';

class EntertainmentScreen extends StatefulWidget {
  const EntertainmentScreen({super.key});

  @override
  _EntertainmentScreenState createState() => _EntertainmentScreenState();
}

class _EntertainmentScreenState extends State<EntertainmentScreen> {
  late Future<List<Entertainment>> _entertainmentFuture;
  List<Entertainment> _allArticles = [];
  List<Entertainment> _filteredArticles = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _entertainmentFuture = _fetchArticles();
    _searchController.addListener(_onSearchChanged);
  }

  Future<List<Entertainment>> _fetchArticles() async {
    final articles = await EntertainmentRepository().getEntertainment();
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
              // Top Bar / Search (Remains the same)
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

              // Section Title (Remains the same)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  'Entertainment Articles',
                  style: TextStyle(
                    fontSize: textProvider.textSize + 2,
                    fontWeight: FontWeight.bold,
                    color: textColor, // Dynamic Title Color
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Article List
              Expanded(
                child: FutureBuilder<List<Entertainment>>(
                  future: _entertainmentFuture,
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
                          'No matching articles found.',
                          style: TextStyle(
                            fontSize: textProvider.textSize,
                            color: textColor, // Dynamic text
                          ),
                        ),
                      );
                    } else {
                      return EntertainmentList(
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
// ARTICLE LIST (Remains the same)
// ----------------------------
class EntertainmentList extends StatelessWidget {
  final List<Entertainment> articles;
  final double textSize;
  final bool isDarkMode;

  const EntertainmentList({
    super.key,
    required this.articles,
    required this.textSize,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final Color titleColor = isDarkMode ? Colors.white : Colors.black;
    final Color subTextColor = isDarkMode ? Colors.grey[400]! : Colors.grey;
    final Color dividerColor =
        isDarkMode ? Colors.grey[800]! : Colors.grey.shade300;

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      separatorBuilder:
          (_, __) => Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: dividerColor,
          ),
      itemBuilder: (context, index) {
        final article = articles[index];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center, // <-- FIXED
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
                          color: Colors.grey.shade200,
                          child: Icon(
                            Icons.broken_image,
                            size: 40,
                            color: subTextColor,
                          ),
                        ),
                  ),
                ),

                const SizedBox(width: 12),

                // ⭐ FIX: Center the text column vertically
                Expanded(
                  child: Align(
                    alignment: Alignment.center, // <-- MAIN FIX
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Category Row
                        Row(
                          children: [
                            Icon(Icons.circle, size: 6, color: subTextColor),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                article.name,
                                style: TextStyle(
                                  fontSize: textSize - 4,
                                  color: subTextColor,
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
                            color: titleColor,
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
                                  color: subTextColor,
                                ),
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
                                color: subTextColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
