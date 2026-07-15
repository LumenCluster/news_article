import 'package:flutter/material.dart';
import '../../data/repository/TechnologyRepository.dart';
import '../../core/widgets/base_news_screen.dart';

class TechnologyScreen extends StatelessWidget {
  const TechnologyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Technology Articles',
      fetchArticles: () async {
        return await TechnologyRepository().getTechnologies();
      },
      noResultsMessage: 'No matching technology articles found.',
    );
  }
}
