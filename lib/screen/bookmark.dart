import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import '../provider/ThemeProvider.dart';
import '../provider/bookmark_provider.dart';
import '../provider/TextSizeProvider.dart';
import 'home/HomeScreen.dart';
import 'detail/detailScreen.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({Key? key}) : super(key: key);

  @override
  _BookmarkPageState createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  String _searchQuery = '';

  // --- REUSABLE ERROR WIDGET FOR NO INTERNET ---
  Widget _buildErrorPlaceholder(bool isDark, double textSize, BuildContext context) {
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
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.black12,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 40,
              color: errorIconColor,
            ),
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
                side: BorderSide(color: isDark ? Colors.white30 : Colors.black26),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
    final bookmarkedArticles = context.watch<BookmarkProvider>().bookmarkedArticles;
    final filteredArticles = bookmarkedArticles
        .where((article) => article.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    // Define Dynamic Colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color iconColor = isDark ? Colors.white : Colors.black87;
    final Color searchBarBg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8);
    final Color searchHintColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color dividerColor = isDark ? Colors.grey[800]! : Colors.grey;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic BG
      body: SafeArea(
        child: Column(
          children: [
            // Search bar (Unchanged)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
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
                        height: 50,
                        decoration: BoxDecoration(
                          color: searchBarBg, // Dynamic Search BG
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(Icons.search, color: searchHintColor), // Dynamic Icon Color
                            ),
                            Expanded(
                              child: TextField(
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value;
                                  });
                                },
                                style: TextStyle(color: textColor), // Input text color
                                decoration: InputDecoration(
                                  hintText: 'topic, media, or journalist',
                                  hintStyle: TextStyle(
                                    color: searchHintColor, // Dynamic Hint Color
                                    fontSize: 16, // Assuming 16 is the standard size for the text field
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
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Bookmark Articles',
                  style: TextStyle(
                    fontSize: textProvider.textSize + 4,
                    fontWeight: FontWeight.bold,
                    color: textColor, // Dynamic Heading Color
                  ),
                ),
              ),
            ),

            // List (Modified to include the error placeholder in the absence of local data)
            Expanded(
              child: filteredArticles.isEmpty
                  ? (_searchQuery.isEmpty
              // Use the network error placeholder when the list is genuinely empty
              // (no bookmarks exist), assuming this scenario might prompt the user
              // to check downloads if they expected articles to be here.
                  ? _buildErrorPlaceholder(isDark, textProvider.textSize, context)
              // Show specific search empty message when a search is active
                  : Center(
                child: Text(
                  'No matching articles found.',
                  style: TextStyle(fontSize: textProvider.textSize, color: subTextColor),
                ),
              )
              )
                  : ListView.builder(
                itemCount: filteredArticles.length,
                itemBuilder: (context, index) {
                  final article = filteredArticles[index];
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
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          Row(
                            // Ensure vertical centering
                            crossAxisAlignment: CrossAxisAlignment.center, // <--- CHANGE FOR VERTICAL ALIGNMENT
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  article.imageUrl,
                                  height: 75,
                                  width: 75,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    height: 75,
                                    width: 75,
                                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                                    child: Icon(Icons.broken_image, color: subTextColor),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      article.name,
                                      style: TextStyle(
                                        fontSize: textProvider.textSize - 4,
                                        color: subTextColor, // Dynamic Subtext Color
                                        fontFamily: "Bricolage_Grotesque",
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            article.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: textProvider.textSize,
                                              fontWeight: FontWeight.bold,
                                              decoration: TextDecoration.underline,
                                              decorationColor: textColor, // Dynamic Underline Color
                                              color: textColor, // Dynamic Title Color
                                              fontFamily: "Bricolage_Grotesque",
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          'By ${article.author}',
                                          style: TextStyle(
                                              fontSize: textProvider.textSize - 2,
                                              color: subTextColor), // Dynamic Subtext Color
                                        ),
                                        const Spacer(),
                                        Text(
                                          _formatDate(DateTime.fromMillisecondsSinceEpoch(
                                              article.createdAt)),
                                          style: TextStyle(
                                              fontSize: textProvider.textSize - 2,
                                              color: subTextColor), // Dynamic Subtext Color
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              SvgPicture.asset(
                                'assets/images/saved.svg',
                                height: 24,
                                width: 24,
                                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn), // Dynamic Icon Color
                              ),
                            ],
                          ),
                          Divider(thickness: 1, color: dividerColor), // Dynamic Divider Color
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }
}