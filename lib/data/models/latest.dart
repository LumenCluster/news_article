import 'base_article.dart';

class Latest implements BaseArticle {
  final int id;
  final String title;
  final String content;
  final String name;
  final int category;
  final String imageUrl;
  final DateTime createdAt;
  final String author;
  final int views;

  Latest({
    required this.id,
    required this.title,
    required this.content,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.createdAt,
    required this.author,
    required this.views,
  });

  @override
  DateTime get createdAtDate => createdAt;

  factory Latest.fromJson(Map<String, dynamic> json) {
    return Latest(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      name: json['name'],
      category: json['category'],
      imageUrl: json['imageUrl'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      author: json['author'],
      views: json['views'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'name': name,
      'category': category,
      'imageUrl': imageUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'author': author,
      'views': views,
    };
  }
}
