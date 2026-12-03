import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../views/widgets/button.dart';
import '../cubit/reviews_cubit.dart';

/// Opens the "Write a review" bottom sheet for [productId]. Reviews are only
/// writable from a delivered order (see OrderDetailsScreen) — this builds its
/// own [ReviewsCubit] so it can be triggered from anywhere without an
/// ancestor provider.
void showReviewFormSheet(BuildContext context, String productId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => BlocProvider(
      create: (_) => ReviewsCubit(
        repo: sl(),
        productId: productId,
        isAuthenticated: true,
      )..load(),
      child: const _ReviewFormSheet(),
    ),
  );
}

class _ReviewFormSheet extends StatefulWidget {
  const _ReviewFormSheet();

  @override
  State<_ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<_ReviewFormSheet> {
  int _rating = 0;
  final _comment = TextEditingController();
  bool _prefilled = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _prefillOnce(ReviewsState state) {
    if (_prefilled || state is! ReviewsLoaded || state.myReview == null) return;
    _prefilled = true;
    _rating = state.myReview!.rating;
    _comment.text = state.myReview!.comment ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return BlocConsumer<ReviewsCubit, ReviewsState>(
      listener: (context, state) {
        if (state is ReviewSubmitSucceeded) Navigator.of(context).pop();
      },
      builder: (context, state) {
        _prefillOnce(state);
        final submitting = state is ReviewsLoaded && state.isSubmitting;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _prefilled && _rating > 0
                    ? 'Edit your review'
                    : 'Rate this product',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              StarRatingPicker(
                rating: _rating,
                onChanged: (v) => setState(() => _rating = v),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _comment,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: 'Share what you thought (optional)',
                  filled: true,
                  fillColor: context.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              CustomButton(
                isLoading: submitting,
                onPressed: _rating == 0 || submitting
                    ? null
                    : () => context.read<ReviewsCubit>().submit(
                        rating: _rating,
                        comment: _comment.text,
                      ),
                child: const Text(
                  'Submit review',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
