import '../serices/base_service.dart';
import '../serices/notification/NotifyService.dart';
import '../models/base_article.dart';

class BaseRepository {
  final BaseService _service = BaseService();

  Future<List<T>> getArticles<T extends BaseArticle>({
    required String url,
    required String categoryKey,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final List<T> articles = await _service.fetchArticles<T>(
      url: url,
      fromJson: fromJson,
    );

    if (articles.isNotEmpty) {
      final latestArticle = articles.first;

      await NotifyService.checkAndShowNotification(
        category: categoryKey,
        articleId: latestArticle.id,
        title: latestArticle.title,
        body: "New $categoryKey article available!",
      );
    }

    return articles;
  }
}
