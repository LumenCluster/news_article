import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../data/models/trending.dart';
import '../../data/repository/trending_news_repository.dart';
import '../../data/serices/ads/interstitial_ad_helper.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../detail/detailScreen.dart';
import '../home/HomeScreen.dart';

class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});

  @override
  _TrendingScreenState createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen> {
  late Future<List<Trending>> _trendingFuture;
  List<Trending> _allArticles = [];
  List<Trending> _filteredArticles = [];
  final TextEditingController _searchController = TextEditingController();
  @override
  void initState() {
    super.initState();

    _trendingFuture = _fetchArticles();
    _searchController.addListener(_onSearchChanged);

    // 🔥 Show Interstitial Ad AFTER screen is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      InterstitialAdService.showAd();
    });
  }
  Future<List<Trending>> _fetchArticles() async {
    final articles = await TrendingNewsRepository().getTrendingNews();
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
        top: true,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button + search bar
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: iconColor, // Dynamic Icon Color
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                        (route) => false,
                      );
                    },
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Container(
                        // FIX 1: Removed fixed height: 50. Used constraints + padding instead.
                        constraints: const BoxConstraints(minHeight: 50),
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
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4.0,
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  maxLines: 1, // Keep input single line
                                  style: TextStyle(
                                    fontSize: textProvider.textSize,
                                    color:
                                        searchInputColor, // Dynamic Input Text Color
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'topic, media, or journalist',
                                    hintStyle: TextStyle(
                                      color:
                                          searchHintColor, // Dynamic Hint Color
                                      fontSize: textProvider.textSize,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true, // Compacts the text field
                                  ),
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
                  'Trending News',
                  style: TextStyle(
                    fontSize: textProvider.textSize + 2,
                    fontWeight: FontWeight.bold,
                    color: textColor, // Dynamic Title Color
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: FutureBuilder<List<Trending>>(
                  future: _trendingFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(color: textColor),
                      );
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
                          'No matching trending articles found.',
                          style: TextStyle(
                            fontSize: textProvider.textSize,
                            color: textColor,
                          ),
                        ),
                      );
                    } else {
                      return TrendingList(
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

class TrendingList extends StatelessWidget {
  final List<Trending> articles;
  final double textSize;
  final bool isDarkMode; // Add this parameter

  const TrendingList({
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

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: articles.length,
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Row(
                  // CHANGE HERE: 'center' aligns the image to the middle vertically
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 75,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => Container(
                              width: 75,
                              height: 75,
                              color:
                                  isDarkMode
                                      ? Colors.grey.shade800
                                      : Colors
                                          .grey
                                          .shade200, // Dynamic Error BG
                              child: Icon(
                                Icons.broken_image,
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
                          Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 4.0),
                                child: Icon(
                                  Icons.circle,
                                  size: 6,
                                  color: subTextColor,
                                ), // Dynamic Dot Color
                              ),
                              Expanded(
                                child: Text(
                                  article.name,
                                  style: TextStyle(
                                    fontSize: textSize - 4,
                                    color:
                                        subTextColor, // Dynamic Subtext Color
                                    fontWeight: FontWeight.w500,
                                    fontFamily: "Bricolage_Grotesque",
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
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
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              Text(
                                'By ${article.author}',
                                style: TextStyle(
                                  fontSize: textSize - 2,
                                  color: subTextColor, // Dynamic Subtext Color
                                  fontFamily: "Bricolage_Grotesque",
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
              Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: dividerColor, // Dynamic Divider Color
              ),
            ],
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
