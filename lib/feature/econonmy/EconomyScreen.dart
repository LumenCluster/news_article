import 'package:flutter/material.dart';
import '../../data/repository/EconomyRepository.dart';
import '../../core/widgets/base_news_screen.dart';

class EconomyScreen extends StatelessWidget {
  const EconomyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Economy Articles',
      fetchArticles: () async {
        return await EconomyRepository().getEconomyArticles();
      },
      noResultsMessage: 'No matching economy articles found.',
    );
  }
}
