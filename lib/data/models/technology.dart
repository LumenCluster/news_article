import 'base_article.dart';

class Technology implements BaseArticle {
  final int id;
  final String title;
  final String content;
  final String name;
  final int category;
  final String imageUrl;
  final int createdAt;
  final String author;
  final int views;

  Technology({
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

  factory Technology.fromJson(Map<String, dynamic> json) {
    return Technology(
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'name': name,
      'category': category,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'author': author,
      'views': views,
    };
  }
}
