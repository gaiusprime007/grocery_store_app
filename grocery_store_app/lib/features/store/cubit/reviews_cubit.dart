import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../models/products/review_model.dart';
import '../data/review_repository.dart';

sealed class ReviewsState extends Equatable {
  const ReviewsState();
  @override
  List<Object?> get props => [];
}

class ReviewsLoading extends ReviewsState {
  const ReviewsLoading();
}

class ReviewsLoaded extends ReviewsState {
  final List<ReviewModel> reviews;
  final double ratingAvg;
  final int ratingCount;

  /// The signed-in user's own review, if any — drives "Edit" vs "Write a review".
  final ReviewModel? myReview;
  final bool isSubmitting;

  const ReviewsLoaded({
    required this.reviews,
    required this.ratingAvg,
    required this.ratingCount,
    this.myReview,
    this.isSubmitting = false,
  });

  ReviewsLoaded copyWith({
    List<ReviewModel>? reviews,
    double? ratingAvg,
    int? ratingCount,
    ReviewModel? myReview,
    bool clearMyReview = false,
    bool? isSubmitting,
  }) {
    return ReviewsLoaded(
      reviews: reviews ?? this.reviews,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      myReview: clearMyReview ? null : (myReview ?? this.myReview),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
    reviews,
    ratingAvg,
    ratingCount,
    myReview,
    isSubmitting,
  ];
}

class ReviewsError extends ReviewsState {
  final String message;
  const ReviewsError(this.message);
  @override
  List<Object?> get props => [message];
}

/// One-shot feedback after a submit attempt — a UI listener reacts to this and
/// then the state falls back to [ReviewsLoaded].
class ReviewSubmitFailed extends ReviewsState {
  final String message;
  final ReviewsLoaded previous;
  const ReviewSubmitFailed(this.message, this.previous);
  @override
  List<Object?> get props => [message, previous];
}

class ReviewSubmitSucceeded extends ReviewsState {
  final ReviewsLoaded next;
  const ReviewSubmitSucceeded(this.next);
  @override
  List<Object?> get props => [next];
}

/// Loads + submits reviews for a single product. A Cubit — each action here is
/// a single direct call with a single result, no timing/ordering concerns.
class ReviewsCubit extends Cubit<ReviewsState> {
  ReviewsCubit({
    required this.repo,
    required this.productId,
    required this.isAuthenticated,
  }) : super(const ReviewsLoading());

  final ReviewRepository repo;
  final String productId;
  final bool isAuthenticated;

  Future<void> load() async {
    emit(const ReviewsLoading());
    try {
      final result = await repo.fetchReviews(productId);
      ReviewModel? mine;
      if (isAuthenticated) {
        try {
          mine = await repo.fetchMyReview(productId);
        } catch (_) {
          // Non-fatal — the review list itself still loaded fine.
        }
      }
      emit(
        ReviewsLoaded(
          reviews: result.reviews,
          ratingAvg: result.ratingAvg,
          ratingCount: result.ratingCount,
          myReview: mine,
        ),
      );
    } on ApiException catch (e) {
      emit(ReviewsError(e.message));
    } catch (_) {
      emit(const ReviewsError('Could not load reviews.'));
    }
  }

  Future<void> submit({required int rating, String? comment}) async {
    final current = state;
    if (current is! ReviewsLoaded) return;
    emit(current.copyWith(isSubmitting: true));
    try {
      await repo.submitReview(
        productId: productId,
        rating: rating,
        comment: comment,
      );
      final result = await repo.fetchReviews(productId);
      final mine = await repo.fetchMyReview(productId);
      final next = ReviewsLoaded(
        reviews: result.reviews,
        ratingAvg: result.ratingAvg,
        ratingCount: result.ratingCount,
        myReview: mine,
      );
      emit(ReviewSubmitSucceeded(next));
      emit(next);
    } on ReviewNotAllowedException catch (e) {
      emit(
        ReviewSubmitFailed(e.message, current.copyWith(isSubmitting: false)),
      );
      emit(current.copyWith(isSubmitting: false));
    } on ApiException catch (e) {
      emit(
        ReviewSubmitFailed(e.message, current.copyWith(isSubmitting: false)),
      );
      emit(current.copyWith(isSubmitting: false));
    }
  }
}
