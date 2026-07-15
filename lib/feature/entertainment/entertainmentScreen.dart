import 'package:flutter/material.dart';
import '../../data/repository/entertainment_repository.dart';
import '../../core/widgets/base_news_screen.dart';

class EntertainmentScreen extends StatelessWidget {
  const EntertainmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Entertainment Articles',
      fetchArticles: () async {
        return await EntertainmentRepository().getEntertainment();
      },
      noResultsMessage: 'No matching entertainment articles found.',
    );
  }
}
