import 'base_article.dart';

class Inspiration implements BaseArticle {
  final int id;
  final String title;
  final String content;
  final String name;
  final int category;
  final String imageUrl;
  final int createdAt;
  final String author;
  final int views;

  Inspiration({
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
  DateTime get createdAtDate => DateTime.fromMillisecondsSinceEpoch(createdAt);

  factory Inspiration.fromJson(Map<String, dynamic> json) {
    return Inspiration(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      name: json['name'],
      category: json['category'],
      imageUrl: json['imageUrl'],
      createdAt: json['createdAt'],
      author: json['author'],
      views: json['views'],
    );
  }
}
