import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../models/orders/order_items_model.dart';
import '../../../models/orders/orders_model.dart';
import 'orders_screen.dart' show OrderStatusBadge;

/// Read-only order detail, shared by customers and admins.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.order});
  final OrdersModel order;

  @override
  Widget build(BuildContext context) {
    final id = order.id ?? '';
    final shortId = id.substring(0, id.length.clamp(0, 8));
    return Scaffold(
      appBar: AppBar(title: Text('Order #$shortId')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(Format.date(order.createdAt),
                    style: const TextStyle(color: AppColors.textSecondary)),
                OrderStatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 20),
            if (order.items.isNotEmpty) ...[
              _section('Items'),
              const SizedBox(height: 8),
              ...order.items.map(_itemRow),
              const Divider(height: 28),
            ],
            _section('Summary'),
            const SizedBox(height: 8),
            _kv('Items', '${order.itemCount}'),
            _kv('Total', Format.money(order.totalAmount), bold: true),
            if (order.address != null) ...[
              const Divider(height: 28),
              _section('Delivery address'),
              const SizedBox(height: 8),
              Text(order.address!.oneLine),
            ],
            if (order.notes != null && order.notes!.isNotEmpty) ...[
              const Divider(height: 28),
              _section('Note'),
              const SizedBox(height: 8),
              Text(order.notes!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _section(String t) =>
      Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));

  Widget _itemRow(OrderItemsModel item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text('${item.name}  ×${item.quantity}',
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Text(Format.money(item.lineTotal)),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          Text(v,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                  fontSize: bold ? 16 : 14)),
        ],
      ),
    );
  }
}
