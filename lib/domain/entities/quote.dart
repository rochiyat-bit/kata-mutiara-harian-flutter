import 'package:equatable/equatable.dart';

class Quote extends Equatable {
  final String id;
  final String content;
  final String? author;
  final String? category;
  final String? imageUrl;
  final DateTime publishedAt;
  final int viewCount;
  final int shareCount;
  final bool isFavorite;

  const Quote({
    required this.id,
    required this.content,
    this.author,
    this.category,
    this.imageUrl,
    required this.publishedAt,
    this.viewCount = 0,
    this.shareCount = 0,
    this.isFavorite = false,
  });

  Quote copyWith({
    String? id,
    String? content,
    String? author,
    String? category,
    String? imageUrl,
    DateTime? publishedAt,
    int? viewCount,
    int? shareCount,
    bool? isFavorite,
  }) {
    return Quote(
      id: id ?? this.id,
      content: content ?? this.content,
      author: author ?? this.author,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      publishedAt: publishedAt ?? this.publishedAt,
      viewCount: viewCount ?? this.viewCount,
      shareCount: shareCount ?? this.shareCount,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
        id,
        content,
        author,
        category,
        imageUrl,
        publishedAt,
        viewCount,
        shareCount,
        isFavorite,
      ];
}
