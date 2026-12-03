import 'package:flutter/material.dart';
import '../../../models/products/product_media_model.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/star_rating.dart';
import '../../../models/products/product_model.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../bloc/event/store_event.dart';
import '../bloc/state/store_state.dart';
import '../bloc/store_bloc.dart';
import 'dart:async';

import '../../notifications/data/notification_repository.dart';
import '../../notifications/data/notification_stream.dart';
import '../../notifications/views/notifications_screen.dart';
import 'product_details_screen.dart';

/// Customer storefront — browse, filter by category, search, add to cart.
/// Matches the Figma Home screen: greeting header, search bar, category
/// pills, and a full-width product list.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StoreBloc(repo: sl())..add(const StoreStarted()),
      child: const _StoreView(),
    );
  }
}

class _StoreView extends StatefulWidget {
  const _StoreView();
  @override
  State<_StoreView> createState() => _StoreViewState();
}

class _StoreViewState extends State<_StoreView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
        context.read<StoreBloc>().add(const StoreLoadMore());
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.pagePadding(context);
    return Scaffold(
      backgroundColor: context.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async =>
              context.read<StoreBloc>().add(const StoreRefreshed()),
          child: BlocBuilder<StoreBloc, StoreState>(
            builder: (context, state) {
              return CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverToBoxAdapter(child: _header(context, pad)),
                  if (state is StoreLoading)
                    const SliverToBoxAdapter(
                      child: SkeletonList.products(itemCount: 3),
                    )
                  else if (state is StoreError)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.wifi_off_rounded,
                        title: 'Something went wrong',
                        message: state.message,
                        onRetry: () =>
                            context.read<StoreBloc>().add(const StoreStarted()),
                      ),
                    )
                  else if (state is StoreLoaded) ...[
                    SliverToBoxAdapter(child: _categories(context, state, pad)),
                    SliverToBoxAdapter(child: _sectionTitle(state, pad)),
                    if (state.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No products found',
                          message: 'Try a different category or search.',
                        ),
                      )
                    else
                      _list(context, state, pad),
                    if (state.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: SkeletonList.products(itemCount: 1),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, double pad) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
        ? 'Good Afternoon'
        : 'Good Evening';
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 16, pad, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Fresh & Healthy',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              // Was a decorative bell with a hardcoded red dot; it now opens
              // the notifications feed and badges the real unread count.
              const _NotificationBell(),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              onChanged: (q) =>
                  context.read<StoreBloc>().add(StoreSearchChanged(q)),
              decoration: InputDecoration(
                hintText: 'Search products or farms...',
                hintStyle: TextStyle(color: context.textDisabled),
                prefixIcon: Icon(Icons.search, color: context.textDisabled),
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categories(BuildContext context, StoreLoaded state, double pad) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: pad, vertical: 4),
        children: [
          _chip(context, 'All', state.selectedCategoryId == null, null),
          for (final c in state.categories)
            _chip(
              context,
              c.name ?? '—',
              state.selectedCategoryId == c.id,
              c.id,
            ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, bool selected, String? id) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () => context.read<StoreBloc>().add(StoreCategorySelected(id)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.primary : context.border,
              width: 1.5,
            ),
            color: selected ? AppColors.primary : context.border,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : context.textPrimary,
              fontWeight: FontWeight.w400,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(StoreLoaded state, double pad) {
    final count = state.visibleProducts.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 20, pad, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Available Products',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            '$count item${count == 1 ? '' : 's'} found',
            style: TextStyle(
              color: context.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, StoreLoaded state, double pad) {
    final products = state.visibleProducts;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
      sliver: SliverList.separated(
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(height: 18),
        itemBuilder: (context, i) => _ProductCard(product: products[i]),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(product: product),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(20),
          // On black the drop shadow does nothing to separate the card from
          // the page, so dark gets a grey outline instead.
          border: context.isDark
              ? Border.all(color: context.border)
              : null,
          boxShadow: context.isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Hero(
                      tag: 'product-${product.id}',
                      // `coverUrl` is the first *image* in the gallery, so a
                      // product whose first media item is a video still shows
                      // a picture here rather than a blank frame.
                      child: AppImage(
                        url: product.coverUrl ?? product.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  // Tells the shopper there's more to see before they tap.
                  if (product.media.length > 1)
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: _MediaCountBadge(media: product.media),
                    ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _StatusPill(inStock: product.inStock),
                  ),
                  if (product.isOrganic)
                    const Positioned(
                      top: 12,
                      left: 12,
                      child: OrganicBadge(compact: true),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      if (product.hasRating) ...[
                        const SizedBox(width: 8),
                        StarRatingDisplay(
                          rating: product.ratingAvg,
                          showCount: false,
                          size: 14,
                        ),
                      ],
                    ],
                  ),
                  if (product.farmName != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 15,
                          color: context.icon,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product.farmName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: Format.money(product.price),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              TextSpan(
                                text: product.unit != null
                                    ? '  per ${product.unit}'
                                    : '',
                                style: TextStyle(
                                  color: context.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: product.inStock && product.id != null
                            ? () {
                                context.read<CartCubit>().addItem(product.id!);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${product.name} added to cart',
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: product.inStock
                                ? AppColors.primary
                                : context.textDisabled,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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


/// Bell + unread badge. Reads the count from the backend, and refreshes when
/// the user comes back from the notifications screen (where they may have
/// marked everything read).
class _NotificationBell extends StatefulWidget {
  const _NotificationBell();

  @override
  State<_NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<_NotificationBell> {
  int _unread = 0;
  StreamSubscription<LiveNotification>? _live;

  @override
  void initState() {
    super.initState();
    _refresh();
    // Badge updates as events arrive, instead of only when the user happens
    // to reopen the tab.
    final stream = sl<NotificationStream>()..connect();
    _live = stream.events.listen((_) => _refresh());
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final n = await sl<NotificationRepository>().unreadCount();
    if (mounted) setState(() => _unread = n);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        );
        await _refresh();
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: context.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_outlined,
              color: context.textPrimary,
            ),
          ),
          if (_unread > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _unread > 99 ? '99+' : '$_unread',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "3" / "▶ 2" — how many photos and clips a product has, shown on its feed
/// card so a gallery isn't hidden behind a single still.
class _MediaCountBadge extends StatelessWidget {
  const _MediaCountBadge({required this.media});
  final List<ProductMediaModel> media;

  @override
  Widget build(BuildContext context) {
    final hasVideo = media.any((m) => m.isVideo);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasVideo ? Icons.play_circle_outline : Icons.photo_library_outlined,
            size: 13,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            '${media.length}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
