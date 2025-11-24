import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../provider/TextSizeProvider.dart';
import '../../model/detail_technology.dart';
import '../provider/ThemeProvider.dart';

class OfflineArticleDetailScreen extends StatelessWidget {
  final DetailTech article;

  const OfflineArticleDetailScreen({Key? key, required this.article}) : super(key: key);

  static String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    // Define dynamic colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.black,
        foregroundColor: Colors.white,
        elevation: isDark ? 0.5 : 4,



      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Image ---
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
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
            const SizedBox(height: 16),

            // --- Title ---
            Text(
              article.title,
              style: TextStyle(
                fontSize: textProvider.textSize + 4,
                fontWeight: FontWeight.bold,
                height: 1.4,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),

            // --- Author & Date ---
            Row(
              children: [
                Text(
                  "By ${article.author}",
                  style: TextStyle(color: subTextColor, fontSize: textProvider.textSize - 4),
                ),
                const SizedBox(width: 6),
                Text("•", style: TextStyle(color: subTextColor, fontSize: textProvider.textSize - 4)),
                const SizedBox(width: 6),
                Text(
                  _formatDate(DateTime.now()), // Replace with proper date if available
                  style: TextStyle(color: subTextColor, fontSize: textProvider.textSize - 4),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // --- Content ---
            Text(
              article.content.isNotEmpty ? article.content : "No description available.",
              style: TextStyle(
                fontSize: textProvider.textSize,
                height: 1.5,
                color: textColor,
              ),
            ),
            const SizedBox(height: 40), // Bottom spacing like DetailTechPage
          ],
        ),
      ),
    );
  }
}
