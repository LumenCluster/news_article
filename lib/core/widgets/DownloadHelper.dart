import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/detail_technology.dart';

class DownloadHelper {
  static const String _key = 'downloaded_articles';

  // -------------------------------
  // SAVE ARTICLE (Prevent Duplicate)
  // -------------------------------
  static Future<void> saveArticle(DetailTech article) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    // Prevent duplicate entries
    if (savedArticles.any((a) {
      try {
        return jsonDecode(a)['id'] == article.id;
      } catch (_) {
        return false;
      }
    })) {
      return; // Already saved
    }

    final newArticle = jsonEncode(article.toJson());
    savedArticles.add(newArticle);

    await prefs.setStringList(_key, savedArticles);
  }

  // -------------------------------
  // GET ALL DOWNLOADED ARTICLES
  // -------------------------------
  static Future<List<DetailTech>> getAllArticles() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    final List<DetailTech> articles = [];

    for (final item in savedArticles) {
      try {
        final data = jsonDecode(item);

        articles.add(
          DetailTech(
            id: data['id'],
            name: data['name'] ?? '',
            title: data['title'] ?? '',
            author: data['author'] ?? '',
            imageUrl: data['imageUrl'] ?? '',
            createdAt: data['createdAt'] is int
                ? data['createdAt']
                : int.tryParse(data['createdAt'].toString()) ?? 0,
            content: data['content'] ?? '',
          ),
        );
      } catch (_) {
        // If corrupted JSON -> Skip it safely
        continue;
      }
    }

    return articles;
  }

  // -------------------------------
  // DELETE SINGLE ARTICLE
  // -------------------------------
  static Future<void> deleteArticle(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    savedArticles.removeWhere((articleJson) {
      try {
        final data = jsonDecode(articleJson);
        return data['id'] == id;
      } catch (_) {
        return false;
      }
    });

    await prefs.setStringList(_key, savedArticles);
  }

  // -------------------------------
  // TOTAL STORAGE USED (bytes)
  // -------------------------------
  static Future<int> getTotalOfflineSize() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    int totalBytes = 0;

    for (final articleJson in savedArticles) {
      totalBytes += utf8.encode(articleJson).length;
    }

    // Estimate SharedPreferences overhead
    totalBytes += savedArticles.length * 40;

    return totalBytes;
  }
// Check if a specific article is downloaded
  static Future<bool> isDownloaded(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    for (final articleJson in savedArticles) {
      try {
        final data = jsonDecode(articleJson);
        if (data['id'] == id) return true;
      } catch (_) {
        continue; // Skip corrupted JSON
      }
    }

    return false;
  }

  // -------------------------------
  // CLEAR ALL DOWNLOADED ARTICLES
  // -------------------------------
  static Future<void> clearAllDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
