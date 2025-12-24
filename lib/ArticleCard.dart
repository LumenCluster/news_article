import 'package:flutter/material.dart';

class ArticleCard extends StatelessWidget {
  final dynamic article; // Sports, Technology, Politics
  final VoidCallback? onTap;

  const ArticleCard({
    Key? key,
    required this.article,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String title = '';
    String imageUrl = '';

    // Determine fields based on model type
    if (article.runtimeType.toString() == 'Sports' ||
        article.runtimeType.toString() == 'Technology' ||
        article.runtimeType.toString() == 'Politics') {
      title = article.title;
      imageUrl = article.imageUrl;
    }

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            // Article Image
            if (imageUrl.isNotEmpty)
              Image.network(
                imageUrl,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
              ),
            // Title overlay
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.black.withOpacity(0.4),
              child: Text(
                title.isNotEmpty ? title : 'No Title',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
