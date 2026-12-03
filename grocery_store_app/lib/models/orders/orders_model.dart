import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';
import 'address_model.dart';
import 'order_items_model.dart';

/// Order status — matches the API enum exactly.
/// The delivery lifecycle. Mirrors ORDER_FLOW in the backend's
/// orders.service.js — the backend is the source of truth for which status an
/// order is in and which move is legal; this enum only renders it.
///
/// `shipped` is gone: it is now [pickedUp].
enum OrderStatus {
  pending,
  confirmed,
  processing,
  packaged,
  pickedUp,
  enRoute,
  arrived,
  delivered,
  cancelled,
}

extension OrderStatusX on OrderStatus {
  /// The wire value the API uses (snake_case).
  String get api => switch (this) {
    OrderStatus.pickedUp => 'picked_up',
    OrderStatus.enRoute => 'en_route',
    _ => name,
  };

  /// Fallback label. Prefer the backend's `status_label` when the payload
  /// carries one, so the wording lives in one place.
  String get label => switch (this) {
    OrderStatus.pending => 'Awaiting confirmation',
    OrderStatus.confirmed => 'Confirmed',
    OrderStatus.processing => 'Processing',
    OrderStatus.packaged => 'Packaged',
    OrderStatus.pickedUp => 'Picked up for delivery',
    OrderStatus.enRoute => 'En route to destination',
    OrderStatus.arrived => 'Arrived',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };

  /// The one place a status colour is defined.
  ///
  /// Badges, the action button that moves an order *to* this status, and the
  /// filter pills all read from here, so "Confirm" is the same blue as the
  /// Confirmed badge and the Confirmed filter — they used to be set
  /// independently in three files.
  Color get color => switch (this) {
    OrderStatus.pending => AppColors.warning,
    OrderStatus.confirmed => AppColors.info,
    OrderStatus.processing => AppColors.info,
    OrderStatus.packaged => AppColors.info,
    // Out for delivery — a distinct violet so "on its way" reads apart from
    // "being prepared".
    OrderStatus.pickedUp => const Color(0xFF7B61FF),
    OrderStatus.enRoute => const Color(0xFF7B61FF),
    OrderStatus.arrived => const Color(0xFF7B61FF),
    OrderStatus.delivered => AppColors.success,
    OrderStatus.cancelled => AppColors.error,
  };

  /// What the button that moves an order *into* this status should say.
  String get actionLabel => switch (this) {
    OrderStatus.confirmed => 'Confirm',
    OrderStatus.processing => 'Start processing',
    OrderStatus.packaged => 'Mark packaged',
    OrderStatus.pickedUp => 'Picked up',
    OrderStatus.enRoute => 'En route',
    OrderStatus.arrived => 'Arrived',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancel',
    OrderStatus.pending => 'Pending',
  };

  /// Whether this order can still be cancelled.
  ///
  /// Only while the farm hasn't accepted it. Once confirmed, the farm has
  /// committed stock and started putting the order together, so cancelling
  /// would leave produce picked for nobody — the remedy after that is a
  /// refund. Mirrors CANCELLABLE in orders.service.js.
  bool get isCancellable => this == OrderStatus.pending;

  /// True once the order can no longer move.
  bool get isTerminal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;

  /// The next step a farm can move this order to, or null at the end.
  OrderStatus? get next {
    if (isTerminal) return null;
    const flow = [
      OrderStatus.pending,
      OrderStatus.confirmed,
      OrderStatus.processing,
      OrderStatus.packaged,
      OrderStatus.pickedUp,
      OrderStatus.enRoute,
      OrderStatus.arrived,
      OrderStatus.delivered,
    ];
    final i = flow.indexOf(this);
    return (i == -1 || i + 1 >= flow.length) ? null : flow[i + 1];
  }

  static OrderStatus parse(String? raw) {
    final v = (raw ?? '').toLowerCase();
    return OrderStatus.values.firstWhere(
      (s) => s.api == v,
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
  final double? subtotal;
  final double? deliveryFee;
  final OrderStatus status;
  final String? createdAt;
  final List<OrderItemsModel> items;
  final AddressModel? address;
  final String? notes;

  /// What was requested at checkout (`card`/`bank_transfer`/`wallet`) —
  /// always present. The `payment*` fields below reflect the actual Paystack
  /// charge record.
  final String? paymentMethod;
  final String? paymentReference;
  final String? paymentStatus;
  final String? paymentProvider;
  final double? platformFee;
  final double? paystackFee;
  final String? paymentCreatedAt;

  /// Rendered wording for [status], straight from the backend when present.
  final String? statusLabel;

  /// Item count computed by the backend. The list endpoint doesn't embed the
  /// items, so counting [items] there always produced "0 items".
  final int? serverItemCount;

  /// Farm name on the list row, so a customer can tell orders apart without
  /// opening each one.
  final String? farmName;

  /// delivery | pickup — decided per farm, so each order in a multi-farm
  /// basket can differ.
  final String? fulfilment;

  /// Product names in the order. The card leads with these — what was
  /// ordered identifies it faster than a reference does.
  final List<String> itemNames;

  /// "Banana" / "Banana +1 more" — what the card shows.
  String get itemsLabel {
    if (itemNames.isEmpty) return '';
    if (itemNames.length == 1) return itemNames.first;
    return '${itemNames.first} +${itemNames.length - 1} more';
  }

  const OrdersModel({
    this.id,
    this.userId,
    this.totalAmount,
    this.subtotal,
    this.deliveryFee,
    this.status = OrderStatus.pending,
    this.createdAt,
    this.items = const [],
    this.address,
    this.notes,
    this.paymentMethod,
    this.paymentReference,
    this.paymentStatus,
    this.paymentProvider,
    this.platformFee,
    this.paystackFee,
    this.paymentCreatedAt,
    this.statusLabel,
    this.serverItemCount,
    this.farmName,
    this.fulfilment,
    this.itemNames = const [],
  });

  /// Prefers the backend's count; falls back to the embedded items on the
  /// detail payload.
  int get itemCount =>
      serverItemCount ?? items.fold(0, (s, i) => s + i.quantity);

  /// The wording to show — backend first, local enum as a fallback.
  String get displayStatus => (statusLabel != null && statusLabel!.isNotEmpty)
      ? statusLabel!
      : status.label;

  factory OrdersModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['order_items'];
    final hasAddressFields =
        json['street'] != null ||
        json['city'] != null ||
        json['region'] != null ||
        json['label'] != null;
    return OrdersModel(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString(),
      // Backend orders use `total`; some payloads use `total_amount`.
      totalAmount: asDouble(json['total_amount'] ?? json['total']),
      subtotal: asDouble(json['subtotal']),
      deliveryFee: asDouble(json['delivery_fee']),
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
          : (hasAddressFields ? AddressModel.fromJson(json) : null),
      paymentMethod: json['payment_method'] as String?,
      paymentReference: json['payment_reference'] as String?,
      paymentStatus: json['payment_status'] as String?,
      paymentProvider: json['payment_provider'] as String?,
      platformFee: asDouble(json['platform_fee']),
      paystackFee: asDouble(json['paystack_fee']),
      paymentCreatedAt: json['payment_created_at'] as String?,
      statusLabel: json['status_label'] as String?,
      // Postgres count() comes back as a *string* ('6'), so the old
      // `as num?` cast threw and the whole list failed to parse.
      //   serverItemCount: (json['item_count'] as num?)?.toInt(),
      serverItemCount: asInt(json['item_count']),
      farmName: json['farm_name'] as String?,
      fulfilment: json['fulfilment']?.toString(),
      itemNames: (json['item_names'] as List? ?? const [])
          .map((e) => e?.toString() ?? '')
          .where((e) => e.isNotEmpty)
          .toList(),
    );
  }

  /// Used when a farm advances an order from the details screen — the new
  /// status is applied in place rather than refetching the whole order.
  OrdersModel copyWith({OrderStatus? status, String? statusLabel}) =>
      OrdersModel(
        id: id,
        userId: userId,
        totalAmount: totalAmount,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        status: status ?? this.status,
        createdAt: createdAt,
        items: items,
        address: address,
        notes: notes,
        paymentMethod: paymentMethod,
        paymentReference: paymentReference,
        paymentStatus: paymentStatus,
        paymentProvider: paymentProvider,
        platformFee: platformFee,
        paystackFee: paystackFee,
        paymentCreatedAt: paymentCreatedAt,
        // Cleared when the status changes so the backend's old wording
        // can't outlive it.
        statusLabel: statusLabel ?? (status != null ? null : this.statusLabel),
        serverItemCount: serverItemCount,
        farmName: farmName,
        itemNames: itemNames,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'total_amount': totalAmount,
    'status': status.api,
    'created_at': createdAt,
    'items': items.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [
    id,
    userId,
    totalAmount,
    subtotal,
    deliveryFee,
    status,
    createdAt,
    paymentMethod,
    paymentReference,
    paymentStatus,
  ];
}
