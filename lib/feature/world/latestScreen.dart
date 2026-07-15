import 'package:flutter/material.dart';
import '../../data/repository/LatestRepository.dart';
import '../../core/widgets/base_news_screen.dart';

class LatestScreen extends StatelessWidget {
  const LatestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Latest Articles',
      fetchArticles: () async {
        return await LatestRepository().getAllLatest();
      },
      noResultsMessage: 'No matching articles found.',
    );
  }
}
