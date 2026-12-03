import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../models/products/review_model.dart';
import '../cubit/reviews_cubit.dart';

/// Read-only reviews list + rating summary. Writing a review happens from a
/// delivered order (see OrderDetailsScreen), never from here — this section
/// only ever displays.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key, required this.isAuthenticated});

  final bool isAuthenticated;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          const Text(
            'Reviews',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          BlocBuilder<ReviewsCubit, ReviewsState>(
            builder: (context, state) {
              if (state is ReviewsLoading) {
                return const SkeletonList(
                  itemCount: 2,
                  padding: EdgeInsets.symmetric(vertical: 12),
                );
              }
              if (state is ReviewsError) {
                return Text(
                  state.message,
                  style: const TextStyle(color: AppColors.error),
                );
              }
              final loaded = state is ReviewsLoaded
                  ? state
                  : (state is ReviewSubmitFailed ? state.previous : null);
              if (loaded == null) return const SizedBox.shrink();

              if (loaded.reviews.isEmpty) {
                return Text(
                  'No reviews yet — be the first to share what you think.',
                  style: TextStyle(color: context.textSecondary),
                );
              }
              return Column(
                children: [
                  Row(
                    children: [
                      StarRatingDisplay(
                        rating: loaded.ratingAvg,
                        count: loaded.ratingCount,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...loaded.reviews.map((r) => _ReviewTile(review: r)),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.reviewerName,
                  style: const TextStyle(fontWeight: FontWeight.w400),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < review.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 15,
                    color: const Color(0xFFFFB800),
                  ),
                ),
              ),
            ],
          ),
          if (review.verifiedPurchase) ...[
            const SizedBox(height: 2),
            const Text(
              'Verified purchase',
              style: TextStyle(color: AppColors.primary, fontSize: 11),
            ),
          ],
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review.comment!,
              style: TextStyle(color: context.textSecondary),
            ),
          ],
          if (review.createdAt != null) ...[
            const SizedBox(height: 6),
            Text(
              Format.shortDate(review.createdAt),
              style: TextStyle(
                color: context.textDisabled,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
