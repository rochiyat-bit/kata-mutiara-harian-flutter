import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/quote.dart';

part 'quote_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class QuoteModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final String? author;

  @HiveField(3)
  final String? category;

  @HiveField(4)
  final String? imageUrl;

  @HiveField(5)
  final DateTime publishedAt;

  @HiveField(6)
  final int viewCount;

  @HiveField(7)
  final int shareCount;

  @HiveField(8)
  bool isFavorite;

  QuoteModel({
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

  factory QuoteModel.fromJson(Map<String, dynamic> json) =>
      _$QuoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$QuoteModelToJson(this);

  Quote toEntity() {
    return Quote(
      id: id,
      content: content,
      author: author,
      category: category,
      imageUrl: imageUrl,
      publishedAt: publishedAt,
      viewCount: viewCount,
      shareCount: shareCount,
      isFavorite: isFavorite,
    );
  }

  factory QuoteModel.fromEntity(Quote quote) {
    return QuoteModel(
      id: quote.id,
      content: quote.content,
      author: quote.author,
      category: quote.category,
      imageUrl: quote.imageUrl,
      publishedAt: quote.publishedAt,
      viewCount: quote.viewCount,
      shareCount: quote.shareCount,
      isFavorite: quote.isFavorite,
    );
  }

  QuoteModel copyWith({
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
    return QuoteModel(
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
}
