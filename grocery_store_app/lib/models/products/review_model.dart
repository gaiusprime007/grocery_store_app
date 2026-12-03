import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';

/// A single product review — `GET/POST /products/{id}/reviews`.
class ReviewModel extends Equatable {
  final String? id;
  final String? productId;
  final String? userId;
  final int rating;
  final String? comment;
  final String? createdAt;
  final bool verifiedPurchase;
  final String reviewerName;

  const ReviewModel({
    this.id,
    this.productId,
    this.userId,
    required this.rating,
    this.comment,
    this.createdAt,
    this.verifiedPurchase = false,
    this.reviewerName = 'Customer',
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id']?.toString(),
      productId: json['product_id']?.toString(),
      userId: json['user_id']?.toString(),
      rating: asInt(json['rating']) ?? 0,
      comment: json['comment'] as String?,
      createdAt: json['created_at'] as String?,
      verifiedPurchase: json['verified_purchase'] == true,
      reviewerName: (json['reviewer_name'] as String?) ?? 'Customer',
    );
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    userId,
    rating,
    comment,
    createdAt,
    verifiedPurchase,
    reviewerName,
  ];
}
