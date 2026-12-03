import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/products/review_model.dart';

/// Result of `GET /products/{id}/reviews` — the review list plus the
/// aggregate rating (mirrors what's already denormalized onto ProductModel,
/// kept fresh here after a submit/delete).
class ReviewsResult {
  final List<ReviewModel> reviews;
  final double ratingAvg;
  final int ratingCount;

  const ReviewsResult({
    required this.reviews,
    required this.ratingAvg,
    required this.ratingCount,
  });
}

/// Thrown when the backend rejects a review because the user hasn't
/// purchased the product (`403`). The UI shows this as a friendly message
/// instead of a generic error.
class ReviewNotAllowedException implements Exception {
  final String message;
  const ReviewNotAllowedException(this.message);
}

class ReviewRepository {
  ReviewRepository({required this.api});

  final ApiClient api;

  Future<ReviewsResult> fetchReviews(String productId) async {
    final res = await api.get(
      path: ApiConstants.productReviews(productId),
      requiresAuth: false,
    );
    final body = res.asMap;
    final list = body['reviews'];
    final reviews = list is List
        ? list
              .whereType<Map<String, dynamic>>()
              .map(ReviewModel.fromJson)
              .toList()
        : <ReviewModel>[];
    return ReviewsResult(
      reviews: reviews,
      ratingAvg: (body['rating_avg'] as num?)?.toDouble() ?? 0,
      ratingCount: (body['rating_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// The signed-in user's own review for this product, or null.
  Future<ReviewModel?> fetchMyReview(String productId) async {
    final res = await api.get(path: ApiConstants.myProductReview(productId));
    final data = res.asMap['review'];
    return data is Map<String, dynamic> ? ReviewModel.fromJson(data) : null;
  }

  /// Create or update the caller's review. Throws [ReviewNotAllowedException]
  /// if the backend says they haven't purchased this product (403).
  Future<ReviewModel> submitReview({
    required String productId,
    required int rating,
    String? comment,
  }) async {
    try {
      final res = await api.post(
        path: ApiConstants.productReviews(productId),
        body: {
          'rating': rating,
          if (comment != null && comment.trim().isNotEmpty)
            'comment': comment.trim(),
        },
      );
      return ReviewModel.fromJson(res.asMap['review'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.forbidden) {
        throw ReviewNotAllowedException(e.message);
      }
      rethrow;
    }
  }

  Future<void> deleteReview(String productId) =>
      api.delete(path: ApiConstants.myProductReview(productId));
}
