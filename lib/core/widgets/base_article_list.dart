import 'package:flutter/material.dart';
import '../../data/models/base_article.dart';
import '../../feature/detail/detailScreen.dart';
import 'ArticleCard.dart';

class BaseArticleList extends StatelessWidget {
  final List<BaseArticle> articles;
  final double textSize;
  final bool isDarkMode;
  final ScrollPhysics? physics;

  const BaseArticleList({
    super.key,
    required this.articles,
    required this.textSize,
    required this.isDarkMode,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    final Color dividerColor =
        isDarkMode ? Colors.grey[800]! : Colors.grey.shade300;

    return ListView.separated(
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      separatorBuilder:
          (_, __) => Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: dividerColor,
          ),
      itemBuilder: (context, index) {
        final article = articles[index];
        return ArticleCard(
          article: article,
          textSize: textSize,
          isDarkMode: isDarkMode,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id),
              ),
            );
          },
        );
      },
    );
  }
}
