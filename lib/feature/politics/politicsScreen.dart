import 'package:flutter/material.dart';
import '../../data/repository/politics_repository.dart';
import '../../core/widgets/base_news_screen.dart';

class PoliticsScreen extends StatelessWidget {
  const PoliticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Politics Articles',
      fetchArticles: () async {
        return await PoliticsRepository().getPolitics();
      },
      noResultsMessage: 'No matching politics articles found.',
    );
  }
}
