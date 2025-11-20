import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../provider/TextSizeProvider.dart';
import '../../model/detail_technology.dart';
import '../provider/ThemeProvider.dart';

class OfflineArticleDetailScreen extends StatelessWidget {
  final DetailTech article;

  const OfflineArticleDetailScreen({Key? key, required this.article}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    // Define Dynamic Colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.grey[500]! : Colors.grey;

    // Dynamic AppBar Colors
    final Color appBarBg = isDark ? const Color(0xFF1E1E1E) : Colors.black;
    final Color appBarFg = isDark ? Colors.white : Colors.white;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic BG
      appBar: AppBar(
        title: Text(
          article.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: appBarFg),
        ),
        backgroundColor: appBarBg, // Dynamic AppBar BG
        foregroundColor: appBarFg, // Dynamic AppBar FG (back button)
        elevation: isDark ? 0.5 : 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image (Centered Horizontally)
            Center( // Center the image horizontally
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: article.imageUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    height: 200,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                    child: Center(
                      child: Icon(Icons.broken_image, size: 100, color: subTextColor),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              article.title,
              style: TextStyle(
                fontSize: textProvider.textSize + 6,
                fontWeight: FontWeight.bold,
                height: 1.3,
                color: textColor, // Dynamic Text Color
              ),
            ),
            const SizedBox(height: 8),
            // Author
            Text(
              "By ${article.author}",
              style: TextStyle(
                  color: subTextColor, // Dynamic Subtext Color
                  fontSize: textProvider.textSize - 2
              ),
            ),
            const SizedBox(height: 16),
            // Content
            Text(
              article.content,
              style: TextStyle(
                fontSize: textProvider.textSize,
                height: 1.5,
                color: textColor, // Dynamic Text Color
              ),
            ),
          ],
        ),
      ),
    );
  }
}