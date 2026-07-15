import 'package:flutter/material.dart';
import '../../data/repository/trending_news_repository.dart';
import '../../core/widgets/base_news_screen.dart';
import '../home/HomeScreen.dart';

class TrendingScreen extends StatelessWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Trending News',
      fetchArticles: () async {
        return await TrendingNewsRepository().getTrendingNews();
      },
      noResultsMessage: 'No matching trending articles found.',
    );
  }
}
