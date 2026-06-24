import 'package:equatable/equatable.dart';

import 'address_model.dart';
import 'order_items_model.dart';

/// Order status — matches the API enum exactly.
enum OrderStatus { pending, processing, shipped, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get api => name; // 'pending', 'processing', ...
  String get label => switch (this) {
    OrderStatus.pending => 'Pending',
    OrderStatus.processing => 'Processing',
    OrderStatus.shipped => 'Shipped',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };

  static OrderStatus parse(String? raw) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == (raw ?? '').toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}

/// Order — `/orders`, `/orders/{id}`, admin variants.
///
/// REWRITTEN to API schema: id, user_id, total_amount, status(enum),
/// created_at. `items`/`address` parsed defensively when the backend embeds
/// them. (Old version coupled to Cart/User; in git.)
class OrdersModel extends Equatable {
  final String? id;
  final String? userId;
  final double? totalAmount;
  final OrderStatus status;
  final String? createdAt;
  final List<OrderItemsModel> items;
  final AddressModel? address;
  final String? notes;

  const OrdersModel({
    this.id,
    this.userId,
    this.totalAmount,
    this.status = OrderStatus.pending,
    this.createdAt,
    this.items = const [],
    this.address,
    this.notes,
  });

  int get itemCount => items.fold(0, (s, i) => s + i.quantity);

  factory OrdersModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['order_items'];
    return OrdersModel(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString(),
      totalAmount: (json['total_amount'] as num?)?.toDouble(),
      status: OrderStatusX.parse(json['status'] as String?),
      createdAt: json['created_at'] as String?,
      notes: json['notes'] as String?,
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(OrderItemsModel.fromJson)
                .toList()
          : const [],
      address: json['address'] is Map<String, dynamic>
          ? AddressModel.fromJson(json['address'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'total_amount': totalAmount,
    'status': status.api,
    'created_at': createdAt,
    'items': items.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [id, userId, totalAmount, status, createdAt];
}
