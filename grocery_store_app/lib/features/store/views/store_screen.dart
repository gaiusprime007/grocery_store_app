import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/products/product_model.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../bloc/event/store_event.dart';
import '../bloc/state/store_state.dart';
import '../bloc/store_bloc.dart';
import 'product_details_screen.dart';

/// Customer storefront — browse, filter by category, search, add to cart.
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
      if (_scroll.position.pixels >=
          _scroll.position.maxScrollExtent - 300) {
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
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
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
                      _grid(context, state, pad),
                    if (state.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Center(child: CircularProgressIndicator()),
                        ),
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
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, 16, pad, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome 👋',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
                const SizedBox(height: 4),
                const Text('Fresh & healthy, straight from the farm',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (q) =>
                context.read<StoreBloc>().add(StoreSearchChanged(q)),
            decoration: const InputDecoration(
              hintText: 'Search products…',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categories(BuildContext context, StoreLoaded state, double pad) {
    if (state.categories.isEmpty) return const SizedBox(height: 8);
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: pad, vertical: 4),
        children: [
          _chip(context, 'All', state.selectedCategoryId == null, null),
          for (final c in state.categories)
            _chip(context, c.name ?? '—',
                state.selectedCategoryId == c.id, c.id),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, bool selected, String? id) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        labelStyle: TextStyle(
            color: selected ? Colors.white : AppColors.textPrimary),
        onSelected: (_) =>
            context.read<StoreBloc>().add(StoreCategorySelected(id)),
      ),
    );
  }

  Widget _grid(BuildContext context, StoreLoaded state, double pad) {
    final products = state.visibleProducts;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(pad, 12, pad, 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Responsive.gridColumns(context),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.70,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) => _ProductCard(product: products[i]),
          childCount: products.length,
        ),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppImage(
                url: product.imageUrl,
                width: double.infinity,
                radius: 16,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(product.inStock ? 'In stock' : 'Out of stock',
                      style: TextStyle(
                          fontSize: 11,
                          color: product.inStock
                              ? AppColors.success
                              : AppColors.error)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(Format.money(product.price),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                      ),
                      InkWell(
                        onTap: product.inStock && product.id != null
                            ? () {
                                context
                                    .read<CartCubit>()
                                    .addItem(product.id!);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(SnackBar(
                                    content: Text('${product.name} added to cart'),
                                    duration: const Duration(seconds: 1),
                                  ));
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: product.inStock
                                ? AppColors.primary
                                : AppColors.textDisabled,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 18),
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
