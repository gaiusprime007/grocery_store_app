import 'package:flutter/material.dart';
import '../../../core/widgets/media_carousel.dart';
import '../data/product_repository.dart';
import '../../../models/delivery/delivery_zone.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../models/products/product_model.dart';
import '../../../views/widgets/button.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../cubit/reviews_cubit.dart';
import 'reviews_section.dart';

/// Product detail — a collapsing image header (via [SliverAppBar]) with a
/// rounded-top white content sheet beneath it. Matches the Figma reference:
/// name + In Stock pill, location, price, rating, description, a Farm
/// Contact card (real seller phone), a circular quantity stepper, an inline
/// Total Price + Add to Cart pill button, and a read-only Reviews section
/// (writing a review happens from a delivered order — see OrderDetailsScreen).
///
/// (Rewritten off a `Stack` + `Positioned`/`Positioned.fill` layout that used
/// hardcoded magic-number offsets — it rendered a blank screen on device.
/// `CustomScrollView`/`SliverAppBar` lets the framework size everything.)
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});
  final ProductModel product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  int _qty = 1;

  /// Whether this farm delivers to the customer's address. Null while loading
  /// or when signed out — no tag is shown then, rather than a guess.
  DeliveryTag? _delivery;

  late final AnimationController _entrance;
  late final Animation<Offset> _slideUp;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entrance, curve: Curves.easeOutCubic));
    _fadeIn = CurvedAnimation(parent: _entrance, curve: Curves.easeOut);
    _entrance.forward();
    _loadDelivery();
  }

  Future<void> _loadDelivery() async {
    final id = widget.product.id;
    if (id == null) return;
    try {
      final res = await sl<ProductRepository>().fetchProductWithDelivery(id);
      if (mounted) setState(() => _delivery = res.delivery);
    } catch (_) {
      // A missing tag just means no tag — never block the page on it.
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  double get _total => (widget.product.price ?? 0) * _qty;

  Future<void> _callFarm(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final authState = context.watch<AuthBloc>().state;
    final isAuthenticated = authState is Authenticated;

    final content = Scaffold(
      backgroundColor: context.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: context.surface,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: _BackButton(onTap: () => Navigator.of(context).pop()),
            ),
            flexibleSpace: FlexibleSpaceBar(
              // The gallery, not one picture: a product can carry several
              // images and video clips, and everything after the first used
              // to be invisible here.
              background: Hero(
                tag: 'product-${p.id}',
                child: MediaCarousel(
                  media: p.media,
                  fallbackUrl: p.imageUrl,
                  // Fills the collapsing app bar rather than a fixed ratio.
                  aspectRatio: 1,
                  borderRadius: 0,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SlideTransition(
              position: _slideUp,
              child: FadeTransition(
                opacity: _fadeIn,
                child: Container(
                  decoration: BoxDecoration(
                    color: context.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  transform: Matrix4.translationValues(0, -20, 0),
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              p.name ?? '—',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusPill(inStock: p.inStock),
                          if (_delivery != null) ...[
                            const SizedBox(width: 8),
                            _DeliveryPill(tag: _delivery!),
                          ],
                        ],
                      ),
                      if (p.farmName != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: context.icon,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                p.farmName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.textSecondary,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Text(
                            Format.money(p.price),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 19,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          if (p.unit != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Text(
                                'per ${p.unit}',
                                style: TextStyle(
                                  color: context.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          if (p.isOrganic) ...[
                            const SizedBox(width: 10),
                            const OrganicBadge(compact: true),
                          ],
                          const Spacer(),
                          // Live rating (falls back to the product's own
                          // snapshot until the reviews cubit finishes loading).
                          BlocBuilder<ReviewsCubit, ReviewsState>(
                            builder: (context, state) {
                              final avg = state is ReviewsLoaded
                                  ? state.ratingAvg
                                  : p.ratingAvg;
                              final count = state is ReviewsLoaded
                                  ? state.ratingCount
                                  : p.ratingCount;
                              if (count <= 0) return const SizedBox.shrink();
                              return StarRatingDisplay(
                                rating: avg,
                                count: count,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.description?.isNotEmpty == true
                            ? p.description!
                            : 'No description provided.',
                        style: TextStyle(
                          color: context.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      if (p.farmPhone != null) ...[
                        const SizedBox(height: 20),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _callFarm(p.farmPhone!),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: context.surface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.call_outlined,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Farm Contact',
                                        style: TextStyle(
                                          color: context.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        p.farmPhone!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      const Text(
                        'Quantity',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _RoundIconButton(
                            icon: Icons.remove,
                            enabled: _qty > 1,
                            background: context.surface,
                            foreground: context.textPrimary,
                            onTap: () => setState(() => _qty--),
                          ),
                          SizedBox(
                            width: 56,
                            child: Text(
                              '$_qty',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _RoundIconButton(
                            icon: Icons.add,
                            enabled: p.inStock,
                            background: AppColors.primary,
                            foreground: context.surface,
                            onTap: () => setState(() => _qty++),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Price',
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            Format.money(_total),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Outside the farm's delivery areas the item can still
                      // be ordered for pickup, so ordering is never blocked —
                      // the customer is just told delivery isn't an option.
                      if (_delivery != null && !_delivery!.available)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'This farm does not deliver to '
                            '${_delivery!.place}. You can still order it for '
                            'pickup from the farm at checkout.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                      CustomButton(
                        onPressed: p.inStock && p.id != null
                            ? () {
                                context.read<CartCubit>().addItem(
                                  p.id!,
                                  quantity: _qty,
                                );
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${p.name} added to cart'),
                                  ),
                                );
                              }
                            : null,
                        child: const Text(
                          'Add to Cart',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      const Divider(height: 44),
                      ReviewsSection(isAuthenticated: isAuthenticated),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (p.id == null) return content;
    return BlocProvider(
      create: (_) => ReviewsCubit(
        repo: sl(),
        productId: p.id!,
        isAuthenticated: isAuthenticated,
      )..load(),
      child: content,
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: context.surface,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.arrow_back, size: 20),
      ),
    );
  }
}

/// Delivery tag: whether this farm delivers to the customer's address, and
/// what it charges there. "Not available" means the item can't be sent there,
/// so no delivery is charged — it simply can't be ordered.
class _DeliveryPill extends StatelessWidget {
  const _DeliveryPill({required this.tag});
  final DeliveryTag tag;

  @override
  Widget build(BuildContext context) {
    final ok = tag.available;
    final bg = ok
        ? (context.isDark ? AppColors.primary : context.mint)
        : (context.isDark ? AppColors.error : AppColors.error.withValues(alpha: 0.12));
    final fg = ok
        ? (context.isDark ? Colors.white : AppColors.primaryDark)
        : (context.isDark ? Colors.white : AppColors.error);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.local_shipping_outlined : Icons.do_not_disturb_alt,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 5),
          Text(
            ok
                ? 'Delivery ${Format.money(tag.fee)}'
                : 'Delivery not available',
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w400,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.inStock});
  final bool inStock;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        // Dark theme uses solid fills (green / red) with white text, matching
        // the Add to Cart button; light keeps the original soft-tinted pill.
        color: context.isDark
            ? (inStock ? AppColors.primary : AppColors.error)
            : (inStock ? context.mint : context.surface),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        inStock ? 'In Stock' : 'Out of Stock',
        style: TextStyle(
          color: context.isDark
              ? Colors.white
              : (inStock ? AppColors.primaryDark : AppColors.error),
          fontWeight: FontWeight.w400,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.enabled,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: enabled ? background : context.surface,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: enabled ? foreground : context.textDisabled,
          size: 20,
        ),
      ),
    );
  }
}
