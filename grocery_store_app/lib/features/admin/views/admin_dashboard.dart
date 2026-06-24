import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/format.dart';
import '../../../models/orders/orders_model.dart';
import '../../orders/views/orders_screen.dart' show OrderStatusBadge;
import '../cubit/admin_categories_cubit.dart';
import '../cubit/admin_orders_cubit.dart';
import '../cubit/admin_products_cubit.dart';

/// Admin overview — headline metrics + recent orders.
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(Responsive.pagePadding(context)),
        children: [
          const Text('Dashboard',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Welcome back — here is your store at a glance.',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          _statsGrid(context),
          const SizedBox(height: 24),
          const Text('Recent orders',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _recentOrders(),
        ],
      ),
    );
  }

  Widget _statsGrid(BuildContext context) {
    return BlocBuilder<AdminProductsCubit, AdminProductsState>(
      builder: (context, ps) {
        return BlocBuilder<AdminOrdersCubit, AdminOrdersState>(
          builder: (context, os) {
            return BlocBuilder<AdminCategoriesCubit, AdminCategoriesState>(
              builder: (context, cs) {
                final productCount =
                    ps is AdminProductsLoaded ? ps.products.length : null;
                final orders =
                    os is AdminOrdersLoaded ? os.orders : <OrdersModel>[];
                final pending = orders
                    .where((o) => o.status == OrderStatus.pending)
                    .length;
                final revenue = orders
                    .where((o) => o.status == OrderStatus.delivered)
                    .fold<double>(0, (s, o) => s + (o.totalAmount ?? 0));
                final categoryCount =
                    cs is AdminCategoriesLoaded ? cs.categories.length : null;

                final cards = [
                  _StatCard('Products', productCount?.toString() ?? '—',
                      Icons.inventory_2_outlined, AppColors.primary),
                  _StatCard('Orders', orders.isEmpty && os is AdminOrdersLoading
                      ? '—'
                      : orders.length.toString(),
                      Icons.receipt_long_outlined, AppColors.info),
                  _StatCard('Pending', pending.toString(),
                      Icons.hourglass_bottom, AppColors.warning),
                  _StatCard('Revenue', Format.money(revenue),
                      Icons.payments_outlined, AppColors.success),
                  _StatCard('Categories', categoryCount?.toString() ?? '—',
                      Icons.category_outlined, const Color(0xFF7B61FF)),
                ];

                final cols = Responsive.value(context,
                    mobile: 2, tablet: 3, desktop: 5);
                // Aspect ratio tuned per breakpoint so cards never overflow.
                final ratio = Responsive.value<double>(context,
                    mobile: 2.0, tablet: 1.9, desktop: 1.7);
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: ratio,
                  children: cards,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _recentOrders() {
    return BlocBuilder<AdminOrdersCubit, AdminOrdersState>(
      builder: (context, state) {
        if (state is AdminOrdersLoading) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
        }
        if (state is AdminOrdersError) {
          return Text(state.message,
              style: const TextStyle(color: AppColors.error));
        }
        final orders = (state as AdminOrdersLoaded).orders.take(6).toList();
        if (orders.isEmpty) {
          return const Text('No orders yet.',
              style: TextStyle(color: AppColors.textSecondary));
        }
        return Column(
          children: orders
              .map((o) => Card(
                    child: ListTile(
                      title: Text(Format.money(o.totalAmount)),
                      subtitle: Text(Format.date(o.createdAt)),
                      trailing: OrderStatusBadge(status: o.status),
                    ),
                  ))
              .toList(),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Horizontal layout — robust against short/wide grid cells (no vertical
    // overflow regardless of column count or screen size).
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value,
                      maxLines: 1,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 2),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
