import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/orders/orders_model.dart';
import '../../orders/views/order_details_screen.dart';
import '../../orders/views/orders_screen.dart' show OrderStatusBadge;
import '../cubit/admin_orders_cubit.dart';

/// Admin order fulfilment — view orders and advance their status.
class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: BlocConsumer<AdminOrdersCubit, AdminOrdersState>(
          listener: (context, state) {
            if (state is AdminOrdersError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is AdminOrdersLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AdminOrdersError) {
              return EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load orders',
                message: state.message,
                onRetry: () => context.read<AdminOrdersCubit>().load(),
              );
            }
            final orders = (state as AdminOrdersLoaded).orders;
            if (orders.isEmpty) {
              return const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No orders yet',
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AdminOrdersCubit>().load(),
              child: ListView.separated(
                padding: EdgeInsets.all(Responsive.pagePadding(context)),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _row(context, orders[i]),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(BuildContext context, OrdersModel o) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: o)),
      ),
      child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Format.money(o.totalAmount),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 2),
                Text('${o.itemCount} item(s) · ${Format.date(o.createdAt)}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          OrderStatusBadge(status: o.status),
          PopupMenuButton<OrderStatus>(
            icon: const Icon(Icons.more_vert),
            onSelected: (s) {
              if (o.id != null) {
                context.read<AdminOrdersCubit>().updateStatus(o.id!, s);
              }
            },
            itemBuilder: (_) => OrderStatus.values
                .map((s) => PopupMenuItem(
                      value: s,
                      child: Text('Mark ${s.label}'),
                    ))
                .toList(),
          ),
        ],
      ),
      ),
    );
  }
}
