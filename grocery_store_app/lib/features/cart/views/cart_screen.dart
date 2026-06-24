import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/cart/cart_items_model.dart';
import '../../checkout/views/checkout_screen.dart';
import '../cubit/cart_cubit.dart';

/// Shopping cart — reads the app-wide [CartCubit].
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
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
            if (state is CartLoading) {
              return const Center(child: CircularProgressIndicator());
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
                    padding: EdgeInsets.all(pad),
                    itemCount: cart.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CartTile(
                      item: cart.items[i],
                      busy: state.isMutating,
                    ),
                  ),
                ),
                _summary(context, cart.subtotal, state.isMutating),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _summary(BuildContext context, double subtotal, bool busy) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal', style: TextStyle(fontSize: 16)),
              Text(Format.money(subtotal),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: busy
                  ? null
                  : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CheckoutScreen(subtotal: subtotal),
                        ),
                      ),
              child: const Text('Proceed to checkout'),
            ),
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          AppImage(url: item.imageUrl, width: 64, height: 64, radius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(Format.money(item.price),
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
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
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: busy || item.id == null
                    ? null
                    : () => context.read<CartCubit>().removeItem(item.id!),
              ),
              Text(Format.money(item.lineTotal),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
