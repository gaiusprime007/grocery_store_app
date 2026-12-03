import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../notifications/data/notification_stream.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/orders/orders_model.dart';
import '../cubit/orders_cubit.dart';
import 'order_details_screen.dart';

/// Customer order history — matches the Figma "Order History" screen: a big
/// left-aligned title + order count, and full-width cards with a dedicated
/// "View Details" button.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrdersCubit(
        repo: sl(),
        liveStream: sl.isRegistered<NotificationStream>()
            ? sl<NotificationStream>()
            : null,
      )..load(),
      child: Scaffold(
        backgroundColor: context.bg,
        body: SafeArea(
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              final count = state is OrdersLoaded ? state.orders.length : null;
              return Column(
                children: [
                  _Header(count: count),
                  Expanded(child: _body(context, state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, OrdersState state) {
    if (state is OrdersLoading) {
      return const SkeletonList(itemCount: 4);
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
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (_, i) => _OrderCard(order: orders[i]),
      ),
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
            'Order History',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            count == null ? ' ' : '$count order${count == 1 ? '' : 's'}',
            style: TextStyle(color: context.textSecondary, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final OrdersModel order;

  String get _code {
    final id = order.id ?? '';
    final tail = id.replaceAll('-', '');
    return 'ORD-${tail.isEmpty ? '000' : tail.substring(0, tail.length.clamp(0, 6)).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    void openDetails() => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                // What was ordered reads faster than the reference, so it
                // leads and the order number sits under it.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (order.itemsLabel.isNotEmpty)
                      Text(
                        order.itemsLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      'Order $_code',
                      style: TextStyle(
                        fontSize: order.itemsLabel.isEmpty ? 17 : 13.5,
                        fontWeight: order.itemsLabel.isEmpty
                            ? FontWeight.w400
                            : FontWeight.w400,
                        color: order.itemsLabel.isEmpty
                            ? context.textPrimary
                            : context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OrderStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            Format.shortDate(order.createdAt),
            style: TextStyle(color: context.textSecondary, fontSize: 13.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 18, color: context.icon),
              const SizedBox(width: 8),
              Text(
                '${order.itemCount} item${order.itemCount == 1 ? '' : 's'}',
                style: TextStyle(color: context.textSecondary, fontSize: 14.5),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: TextStyle(color: context.textSecondary, fontSize: 14.5),
              ),
              Text(
                Format.money(order.totalAmount),
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w400,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: Material(
              // The light grey pill stayed light in dark mode, and the label
              // inherited white — near-white text on a near-white button.
              //   color: const Color(0xFFF1F2F1),
              color: context.isDark
                  ? Colors.transparent
                  : const Color(0xFFF1F2F1),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: openDetails,
                child: Ink(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: context.isDark
                        ? Border.all(
                            color: AppColors.primary.withValues(alpha: 0.55),
                          )
                        : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        'View Details',
                        style: TextStyle(
                          // Green label in dark, to match the themed icons.
                          color: context.isDark
                              ? AppColors.primary
                              : context.textPrimary,
                          fontWeight: FontWeight.w400,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Colour-coded order status pill (shared with admin).
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});
  final OrderStatus status;

  // Single source of truth — see OrderStatusX.color.
  Color get _color => status.color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: _color,
          fontWeight: FontWeight.w400,
          fontSize: 12.5,
        ),
      ),
    );
  }
}
