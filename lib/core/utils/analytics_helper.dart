import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsHelper {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Logs a screen view. 
  /// Use this for manual tracking of tabs or internal PageViews.
  static Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(
      screenName: screenName,
    );
  }

  /// Logs a custom event.
  static Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  /// Logs a share event.
  static Future<void> logShare(String contentId, String contentType) async {
    await _analytics.logShare(
      contentType: contentType,
      itemId: contentId,
      method: 'system_share',
    );
  }

  /// Logs a bookmark action.
  static Future<void> logBookmark(int articleId, String title, bool isBookmarked) async {
    await _analytics.logEvent(
      name: isBookmarked ? 'add_bookmark' : 'remove_bookmark',
      parameters: {
        'article_id': articleId,
        'article_title': title,
      },
    );
  }

  /// Logs category selection.
  static Future<void> logCategorySelection(String categoryName) async {
    await _analytics.logEvent(
      name: 'select_category',
      parameters: {
        'category_name': categoryName,
      },
    );
  }
}
