import 'package:flutter/material.dart';
import '../../data/repository/english_repository.dart';
import '../../core/widgets/base_news_screen.dart';

class EnglishScreen extends StatelessWidget {
  const EnglishScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'English Articles',
      fetchArticles: () async {
        return await EnglishRepository().getEnglishArticles();
      },
      noResultsMessage: 'No matching english articles found.',
    );
  }
}
