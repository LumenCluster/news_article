import 'package:flutter/material.dart';
import '../../core/widgets/base_news_screen.dart';
import '../../data/repository/base_repository.dart';
import '../../data/models/inspiration.dart';

class InspirationScreen extends StatelessWidget {
  const InspirationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Inspiration',
      fetchArticles: () => BaseRepository().getArticles<Inspiration>(
        url: 'https://news-backend-88pj.onrender.com/Inspiration/articles',
        categoryKey: 'INSPIRATION',
        fromJson: Inspiration.fromJson,
      ),
      noResultsMessage: 'No Inspiration articles found.',
    );
  }
}
