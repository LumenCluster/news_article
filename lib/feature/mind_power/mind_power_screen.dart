import 'package:flutter/material.dart';
import '../../core/widgets/base_news_screen.dart';
import '../../data/repository/base_repository.dart';
import '../../data/models/mind_power.dart';

class MindPowerScreen extends StatelessWidget {
  const MindPowerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseNewsScreen(
      title: 'Mind Power',
      fetchArticles: () => BaseRepository().getArticles<MindPower>(
        url: 'https://news-backend-88pj.onrender.com/Mind%20Powers%20&%20Spirituality/articles',
        categoryKey: 'MIND POWER',
        fromJson: MindPower.fromJson,
      ),
      noResultsMessage: 'No Mind Power articles found.',
    );
  }
}
