import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/detail_technology.dart';

class DownloadHelper {
  static const String _key = 'downloaded_articles';

  // Save a new article locally
  static Future<void> saveArticle(DetailTech article) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    // Convert article to JSON
    final newArticle = jsonEncode({
      'id': article.id,
      'name': article.name,
      'title': article.title,
      'author': article.author,
      'imageUrl': article.imageUrl,
      'createdAt': article.createdAt,
      'content': article.content,
    });

    // Avoid duplicate saves
    if (!savedArticles.any((a) => jsonDecode(a)['id'] == article.id)) {
      savedArticles.add(newArticle);
      await prefs.setStringList(_key, savedArticles);
    }
  }

  // Retrieve all saved articles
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
        createdAt: data['createdAt'] ?? 0,
        content: data['content'] ?? '',
      );
    }).toList();
  }

  // Delete an article by ID
  static Future<void> deleteArticle(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedArticles = prefs.getStringList(_key) ?? [];

    savedArticles.removeWhere((a) => jsonDecode(a)['id'] == id);
    await prefs.setStringList(_key, savedArticles);
  }
}
