import 'package:flutter/material.dart';
import '../../core/widgets/base_news_screen.dart';
import '../../data/repository/base_repository.dart';
import '../../data/models/success_stories.dart';

class SuccessStoriesScreen extends StatelessWidget {
  const SuccessStoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Success Stories',
      fetchArticles: () => BaseRepository().getArticles<SuccessStories>(
        url: 'https://news-backend-88pj.onrender.com/Success%20Stories/articles',
        categoryKey: 'SUCCESS STORIES',
        fromJson: SuccessStories.fromJson,
      ),
      noResultsMessage: 'No Success Stories found.',
    );
  }
}
