import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/cart/cart_items_model.dart';
import '../../checkout/views/checkout_screen.dart';
import '../cubit/cart_cubit.dart';

/// Shopping cart — reads the app-wide [CartCubit]. Matches the Figma "My
/// Cart" screen: big left-aligned title + item count, shadowed item cards,
/// and a summary card with Subtotal/Delivery Fee/Total before checkout.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // Matches the backend's flat delivery fee (checkout.service.js) — shown
  // here for a preview total; the exact figure is confirmed during payment.
  static const double _deliveryFee = 10.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: BlocConsumer<CartCubit, CartState>(
          listener: (context, state) {
            if (state is CartError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final count = state is CartLoaded ? state.cart.itemCount : null;
            return Column(
              children: [
                _Header(count: count),
                Expanded(child: _body(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, CartState state) {
    if (state is CartLoading) {
      return const SkeletonList(itemCount: 3);
    }
    if (state is CartError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load cart',
        message: state.message,
        onRetry: () => context.read<CartCubit>().load(),
      );
    }
    final cart = (state as CartLoaded).cart;
    if (cart.isEmpty) {
      return const EmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'Your cart is empty',
        message: 'Browse the store and add some fresh produce.',
      );
    }
    final pad = Responsive.pagePadding(context);
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(pad, 20, pad, 20),
            itemCount: cart.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, i) =>
                _CartTile(item: cart.items[i], busy: state.isMutating),
          ),
        ),
        _summary(context, cart.subtotal, state.isMutating),
      ],
    );
  }

  Widget _summary(BuildContext context, double subtotal, bool busy) {
    final total = subtotal + _deliveryFee;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: BoxDecoration(
        color: context.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _summaryRow(context, 'Subtotal', subtotal),
          const SizedBox(height: 10),
          _summaryRow(context, 'Delivery Fee', _deliveryFee),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          _summaryRow(context, 'Total', total, bold: true),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: busy
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                    ),
              child: const Text('Proceed to Checkout'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    BuildContext context,
    String label,
    double amount, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 17 : 15,
            color: bold ? context.textPrimary : context.textSecondary,
          ),
        ),
        Text(
          Format.money(amount),
          style: TextStyle(
            fontSize: bold ? 19 : 15,
            color: bold ? AppColors.primaryDark : context.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count});
  final int? count;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      decoration: BoxDecoration(
        color: context.surface,
        border: Border(bottom: BorderSide(color: context.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (canPop)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).pop(),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.arrow_back, size: 22),
                ),
              ),
            ),
          const Text(
            'My Cart',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            count == null ? ' ' : '$count item${count == 1 ? '' : 's'}',
            style: TextStyle(color: context.textSecondary, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item, required this.busy});
  final CartItemsModel item;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppImage(url: item.imageUrl, width: 68, height: 68, radius: 14),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.5,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: busy || item.id == null
                          ? null
                          : () =>
                                context.read<CartCubit>().removeItem(item.id!),
                    ),
                  ],
                ),
                if (item.farmName != null && item.farmName!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.farmName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Format.money(item.price),
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w400,
                        fontSize: 15.5,
                      ),
                    ),
                    QuantityStepper(
                      quantity: item.quantity,
                      busy: busy,
                      onChanged: (v) {
                        if (item.id != null) {
                          context.read<CartCubit>().updateQuantity(item.id!, v);
                        }
                      },
                    ),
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
