import 'package:flutter/material.dart';
import '../theme/theme_x.dart';


/// Read-only star rating display, e.g. "★★★★☆ 4.2 (18)". Never shown unless
/// there's a real rating — callers should check `product.hasRating` first.
class StarRatingDisplay extends StatelessWidget {
  const StarRatingDisplay({
    super.key,
    required this.rating,
    this.count,
    this.size = 16,
    this.showCount = true,
  });

  final double rating;
  final int? count;
  final double size;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size, color: const Color(0xFFFFB800)),
        SizedBox(width: size * 0.25),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: size * 0.85,
            fontWeight: FontWeight.w400,
            color: context.textPrimary,
          ),
        ),
        if (showCount && count != null) ...[
          SizedBox(width: size * 0.25),
          Text(
            '($count)',
            style: TextStyle(
              fontSize: size * 0.8,
              color: context.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Tappable 1-5 star picker for writing a review.
class StarRatingPicker extends StatelessWidget {
  const StarRatingPicker({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 36,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        final filled = i < rating;
        return InkWell(
          borderRadius: BorderRadius.circular(size),
          onTap: () => onChanged(i + 1),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: filled ? const Color(0xFFFFB800) : context.textDisabled,
            ),
          ),
        );
      }),
    );
  }
}
