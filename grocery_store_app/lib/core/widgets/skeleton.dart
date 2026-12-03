import 'package:flutter/material.dart';

import '../theme/theme_x.dart';

/// Skeleton / shimmer placeholders.
///
/// Replaces the spinner on screens that load *content* — lists, cards,
/// details. A skeleton shows the shape of what's coming, so the layout
/// doesn't jump when data lands and the wait reads as progress rather than a
/// stalled screen.
///
/// Spinners are kept where a skeleton would make no sense: inside buttons,
/// small inline busy states, and the splash screen.
///
/// Implemented locally rather than via a package — it's one animated gradient,
/// and it keeps the palette tied to the app's own theme in both light and dark.

/// Drives one shimmer animation for everything beneath it. Nesting several
/// [Skeleton]s under a single [Shimmer] keeps them all in phase, instead of
/// each box pulsing on its own clock.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.isDark
        ? const Color(0xFF1E1E20)
        : const Color(0xFFE9ECEA);
    final highlight = context.isDark
        ? const Color(0xFF2C2C30)
        : const Color(0xFFF7F9F8);

    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            // Sweep the highlight across the full width, left to right.
            final dx = bounds.width * (_c.value * 2 - 0.5);
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
              transform: _SlideGradient(dx),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Shifts a gradient horizontally by [dx] logical pixels.
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.dx);
  final double dx;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(dx, 0, 0);
}

/// One grey block standing in for a piece of content.
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 8,
    this.margin,
  });

  /// Full-width line.
  const Skeleton.line({super.key, this.width, this.height = 12, this.margin})
    : radius = 6;

  /// Square-ish block for images and avatars.
  const Skeleton.box({
    super.key,
    this.width,
    this.height = 80,
    this.radius = 14,
    this.margin,
  });

  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        // The colour is irrelevant — the Shimmer's ShaderMask paints over it —
        // but it must be opaque for the mask to show.
        color: context.isDark
            ? const Color(0xFF1E1E20)
            : const Color(0xFFE9ECEA),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A card shaped like one product in the storefront feed.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(20),
        border: context.isDark ? Border.all(color: context.border) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AspectRatio(
            aspectRatio: 16 / 10,
            child: Skeleton(height: double.infinity, radius: 0),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Skeleton.line(width: 150, height: 15),
                SizedBox(height: 8),
                Skeleton.line(width: 96),
                SizedBox(height: 14),
                Row(
                  children: [
                    Skeleton.line(width: 70, height: 18),
                    Spacer(),
                    Skeleton(width: 34, height: 34, radius: 10),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A row shaped like an order card, a cart line, or a notification tile —
/// leading block, two lines of text, trailing amount.
class ListRowSkeleton extends StatelessWidget {
  const ListRowSkeleton({super.key, this.leadingSize = 56, this.lines = 2});

  final double leadingSize;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: context.isDark ? Border.all(color: context.border) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton.box(width: leadingSize, height: leadingSize),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Skeleton.line(width: 140, height: 14),
                for (var i = 1; i < lines; i++) ...[
                  const SizedBox(height: 8),
                  Skeleton.line(width: i.isEven ? 180 : 110),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Skeleton.line(width: 56, height: 14),
        ],
      ),
    );
  }
}

/// Full-screen placeholder list. [itemBuilder] defaults to [ListRowSkeleton].
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemCount = 5,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 24),
    this.spacing = 12,
    this.leadingSize = 56,
    this.itemBuilder,
  });

  /// Feed of product cards, matching the storefront.
  const SkeletonList.products({
    super.key,
    this.itemCount = 3,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 24),
    this.spacing = 16,
  }) : itemBuilder = _productBuilder,
       leadingSize = 56;

  final int itemCount;
  final EdgeInsetsGeometry padding;
  final double spacing;

  /// Size of each row's leading block — smaller for compact lists like
  /// addresses and payout methods.
  final double leadingSize;

  final WidgetBuilder? itemBuilder;

  static Widget _productBuilder(BuildContext _) => const ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final build =
        itemBuilder ?? (_) => ListRowSkeleton(leadingSize: leadingSize);
    return Shimmer(
      child: ListView.separated(
        // The list is a placeholder — it shouldn't scroll or bounce.
        physics: const NeverScrollableScrollPhysics(),
        // Sized to its content, so it can sit inside another scrollable (a
        // SliverToBoxAdapter, a parent ListView) without the viewport being
        // handed unbounded height.
        shrinkWrap: true,
        padding: padding,
        itemCount: itemCount,
        separatorBuilder: (_, _) => SizedBox(height: spacing),
        itemBuilder: (context, _) => build(context),
      ),
    );
  }
}

/// Placeholder for a details screen: a header block then paragraphs.
class SkeletonDetail extends StatelessWidget {
  const SkeletonDetail({super.key, this.showHeaderBox = true});

  final bool showHeaderBox;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (showHeaderBox) ...[
            const Skeleton.box(height: 120),
            const SizedBox(height: 20),
          ],
          const Skeleton.line(width: 160, height: 16),
          const SizedBox(height: 14),
          const ListRowSkeleton(leadingSize: 48),
          const SizedBox(height: 12),
          const ListRowSkeleton(leadingSize: 48),
          const SizedBox(height: 24),
          const Skeleton.line(width: 130, height: 16),
          const SizedBox(height: 14),
          const Skeleton.line(),
          const SizedBox(height: 10),
          const Skeleton.line(width: 220),
          const SizedBox(height: 10),
          const Skeleton.line(width: 180),
        ],
      ),
    );
  }
}
