import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/detail_technology.dart';

class BookmarkProvider extends ChangeNotifier {
  final List<DetailTech> _bookmarkedArticles = [];
  List<DetailTech> get bookmarkedArticles => _bookmarkedArticles;

  static const String _storageKey = 'bookmarked_articles';

  BookmarkProvider() {
    _loadBookmarks(); // Load bookmarks on startup
  }

  void toggleBookmark(DetailTech article) {
    final isBookmarked = _bookmarkedArticles.any((a) => a.id == article.id);
    if (isBookmarked) {
      _bookmarkedArticles.removeWhere((a) => a.id == article.id);
    } else {
      _bookmarkedArticles.add(article);
    }
    _saveBookmarks(); // Save after change
    notifyListeners();
  }

  bool isBookmarked(int id) {
    return _bookmarkedArticles.any((a) => a.id == id);
  }

  Future<void> _saveBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = _bookmarkedArticles
        .map((article) => json.encode(article.toJson()))
        .toList();
    await prefs.setStringList(_storageKey, jsonList);
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? jsonList = prefs.getStringList(_storageKey);
    if (jsonList != null) {
      _bookmarkedArticles.clear();
      _bookmarkedArticles.addAll(jsonList
          .map((jsonStr) => DetailTech.fromJson(json.decode(jsonStr))));
      notifyListeners();
    }
  }
}
