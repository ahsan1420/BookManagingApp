class Book {
  final String id;
  String title;
  String author;
  String? description;
  String? coverUrl;
  DateTime? publishedAt;
  List<String> tags;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.description,
    this.coverUrl,
    this.publishedAt,
    List<String>? tags,
  }) : tags = tags ?? [];

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      description: json['description'],
      coverUrl: json['coverUrl'],
      publishedAt: json['publishedAt'] != null ? DateTime.tryParse(json['publishedAt']) : null,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'description': description,
      'coverUrl': coverUrl,
      'publishedAt': publishedAt?.toIso8601String(),
      'tags': tags,
    };
  }
}


