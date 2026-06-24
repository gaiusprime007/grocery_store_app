import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/orders/orders_model.dart';
import '../cubit/orders_cubit.dart';
import 'order_details_screen.dart';

/// Customer order history.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersCubit(repo: sl())..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('My Orders')),
        body: SafeArea(
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              if (state is OrdersLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is OrdersError) {
                return EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Could not load orders',
                  message: state.message,
                  onRetry: () => context.read<OrdersCubit>().load(),
                );
              }
              final orders = (state as OrdersLoaded).orders;
              if (orders.isEmpty) {
                return const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders yet',
                  message: 'Your placed orders will show up here.',
                );
              }
              return RefreshIndicator(
                onRefresh: () => context.read<OrdersCubit>().load(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _OrderCard(order: orders[i]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final OrdersModel order;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
      ),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #${order.id?.substring(0, order.id!.length.clamp(0, 8)) ?? ''}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(Format.date(order.createdAt),
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${order.itemCount} item(s)',
                  style: const TextStyle(color: AppColors.textSecondary)),
              Text(Format.money(order.totalAmount),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

/// Colour-coded order status pill (shared with admin).
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});
  final OrderStatus status;

  Color get _color => switch (status) {
        OrderStatus.pending => AppColors.warning,
        OrderStatus.processing => AppColors.info,
        OrderStatus.shipped => const Color(0xFF7B61FF),
        OrderStatus.delivered => AppColors.success,
        OrderStatus.cancelled => AppColors.error,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status.label,
          style: TextStyle(
              color: _color, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
