import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../data/models/trending.dart';
import '../../../core/widgets/error_placeholder.dart';
import '../../detail/detailScreen.dart';

class TrendingNewsSection extends StatelessWidget {
  final Future<List<Trending>> trendingNewsFuture;
  final PageController trendingPageController;
  final bool isDark;
  final double textSize;
  final Function(List<Trending>) onUpdateWidget;

  const TrendingNewsSection({
    super.key,
    required this.trendingNewsFuture,
    required this.trendingPageController,
    required this.isDark,
    required this.textSize,
    required this.onUpdateWidget,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Trending>>(
      future: trendingNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return ErrorPlaceholder(isDark: isDark, textSize: textSize, onActionPressed: () => Navigator.pushNamed(context, '/downloads'));
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No trending news available.'));

        final news = snapshot.data!;
        onUpdateWidget(news);

        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: trendingPageController,
                itemCount: news.length,
                itemBuilder: (context, index) {
                  final article = news[index];
                  return _TrendingCard(article: article, isDark: isDark, textSize: textSize, index: index);
                },
              ),
            ),
            const SizedBox(height: 10),
            SmoothPageIndicator(
              controller: trendingPageController,
              count: news.length,
              effect: const WormEffect(dotColor: Colors.grey, activeDotColor: Colors.blue, dotHeight: 8, dotWidth: 8, spacing: 6),
            ),
          ],
        );
      },
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final Trending article;
  final bool isDark;
  final double textSize;
  final int index;

  const _TrendingCard({required this.article, required this.isDark, required this.textSize, required this.index});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailTechPage(articleId: article.id))),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: article.imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                errorWidget: (_, __, ___) => Image.asset('assets/images/default_image.png'),
              ),
            ),
            Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.black.withOpacity(0.4))),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: isDark ? Colors.grey[800] : Colors.white, borderRadius: BorderRadius.circular(30)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_fire_department, color: Colors.orange, size: 16),
                        Text(' trending #${index + 1}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: textSize, color: isDark ? Colors.white : Colors.black)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(article.name, style: TextStyle(fontSize: textSize, color: Colors.white70)),
                  Text(article.title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: textSize), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('By ${article.author}', style: TextStyle(fontSize: textSize, color: Colors.white70)),
                      Text(DateFormat.yMMMd().format(article.createdAtDate), style: const TextStyle(fontSize: 12, color: Colors.white70)),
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
