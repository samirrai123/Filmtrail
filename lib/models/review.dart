class Review {
  final String id;
  final String author;
  final String content;
  final String authorDetails;
  final DateTime createdAt;
  final String url;
  final double rating;

  Review({
    required this.id,
    required this.author,
    required this.content,
    required this.authorDetails,
    required this.createdAt,
    required this.url,
    required this.rating,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      author: json['author'] ?? '',
      content: json['content'] ?? '',
      authorDetails: json['author_details']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      url: json['url'] ?? '',
      rating: (json['author_details']?['rating'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author,
      'content': content,
      'author_details': authorDetails,
      'created_at': createdAt.toIso8601String(),
      'url': url,
      'rating': rating,
    };
  }
}