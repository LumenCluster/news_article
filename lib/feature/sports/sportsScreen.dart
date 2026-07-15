import 'package:flutter/material.dart';
import '../../data/repository/SportsRepository.dart';
import '../../core/widgets/base_news_screen.dart';

class SportsScreen extends StatelessWidget {
  const SportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Sports Articles',
      fetchArticles: () async {
        return await SportsRepository().getSports();
      },
      noResultsMessage: 'No matching sports articles found.',
    );
  }
}
