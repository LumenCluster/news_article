class DetailTech {
  final int id;
  final String name;
  final String title;
  final String author;
  final String imageUrl;
  final int createdAt;
  final String content;

  DetailTech({
    required this.id,
    required this.name,
    required this.title,
    required this.author,
    required this.imageUrl,
    required this.createdAt,
    required this.content,
  });

  factory DetailTech.fromJson(Map<String, dynamic> json) {
    return DetailTech(
      id: json['id'],
      name: json['name'],
      title: json['title'],
      author: json['author'],
      imageUrl: json['imageUrl'],
      createdAt: json['createdAt'],
      content: json['content'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'title': title,
      'author': author,
      'imageUrl': imageUrl,
      'createdAt': createdAt,
      'content': content,
    };
  }
}
