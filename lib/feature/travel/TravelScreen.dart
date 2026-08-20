import 'package:flutter/material.dart';
import '../../data/repository/travel_repository.dart';
import '../../core/widgets/base_news_screen.dart';

class TravelScreen extends StatelessWidget {
  const TravelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Editorial Articles',
      fetchArticles: () async {
        return await TravelRepository().getTravelArticles();
      },
      searchHint: 'topic, place, or author',
      noResultsMessage: 'No matching travel articles found.',
    );
  }
}
