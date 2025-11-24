import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/detail_technology.dart';

class DownloadHelper {
  static const String _key = 'downloaded_articles';

  // Save article
  static Future<void> saveArticle(DetailTech article) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    final newArticle = jsonEncode({
      'id': article.id,
      'name': article.name,
      'title': article.title,
      'author': article.author,
      'imageUrl': article.imageUrl,
      'createdAt': article.createdAt,
      'content': article.content,
    });

    if (!savedArticles.any((a) => jsonDecode(a)['id'] == article.id)) {
      savedArticles.add(newArticle);
      await prefs.setStringList(_key, savedArticles);
    }
  }

  // Retrieve all articles
  static Future<List<DetailTech>> getAllArticles() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    return savedArticles.map((a) {
      final data = jsonDecode(a);
      return DetailTech(
        id: data['id'],
        name: data['name'] ?? '',
        title: data['title'] ?? '',
        author: data['author'] ?? '',
        imageUrl: data['imageUrl'] ?? '',
        createdAt: data['createdAt'] is int
            ? data['createdAt']
            : int.tryParse(data['createdAt'].toString()) ?? 0,
        content: data['content'] ?? '',
      );
    }).toList();
  }

  // Delete one article
  static Future<void> deleteArticle(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    savedArticles.removeWhere((a) => jsonDecode(a)['id'] == id);
    await prefs.setStringList(_key, savedArticles);
  }

  // Calculate total storage used
  static Future<int> getTotalOfflineSize() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    int totalBytes = 0;

    for (final articleJson in savedArticles) {
      totalBytes += utf8.encode(articleJson).length;
    }

    // Small overhead of SharedPreferences storage
    totalBytes += savedArticles.length * 50;

    return totalBytes;
  }

  // Clear all articles
  static Future<void> clearAllDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
