import 'base_article.dart';

class NotificationModel implements BaseArticle {
  final int id;
  final String title;
  final String name;
  final String imageUrl;
  final String author;
  final bool isRead;
  final int createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.name,
    required this.imageUrl,
    required this.author,
    required this.isRead,
    required this.createdAt,
  });

  @override
  DateTime get createdAtDate => DateTime.fromMillisecondsSinceEpoch(createdAt);

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      title: json['title'],
      name: json['name'],
      imageUrl: json['imageUrl'],
      author: json['author'],
      isRead: json['isRead'],
      createdAt: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'name': name,
      'imageUrl': imageUrl,
      'author': author,
      'isRead': isRead,
      'createdAt': createdAt,
    };
  }
}
