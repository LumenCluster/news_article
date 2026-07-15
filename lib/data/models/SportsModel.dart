import 'base_article.dart';

class Sports implements BaseArticle {
  final int id;
  final String title;
  final String content;
  final String name;
  final int category;
  final String imageUrl;
  final DateTime createdAt;
  final String author;
  final int views;

  Sports({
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

  factory Sports.fromJson(Map<String, dynamic> json) {
    return Sports(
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
}
