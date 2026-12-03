import 'package:equatable/equatable.dart';
import '../../core/utils/parse.dart';

import 'orders_model.dart';
import 'payment_summary_model.dart';

/// One step in an order's delivery timeline (`order_status_events`).
class OrderStatusEvent extends Equatable {
  final OrderStatus status;
  final String label;
  final String? note;
  final String? createdAt;

  const OrderStatusEvent({
    required this.status,
    required this.label,
    this.note,
    this.createdAt,
  });

  factory OrderStatusEvent.fromJson(Map<String, dynamic> json) {
    final status = OrderStatusX.parse(json['status'] as String?);
    return OrderStatusEvent(
      status: status,
      label: json['label'] as String? ?? status.label,
      note: json['note'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  @override
  List<Object?> get props => [status, label, note, createdAt];
}

/// A farm, as shown to the customer who bought from it.
class OrderFarm extends Equatable {
  final String? id;
  final String? name;
  final String? phoneNumber;
  final String? region;
  final String? street;
  final String? city;

  const OrderFarm({
    this.id,
    this.name,
    this.phoneNumber,
    this.region,
    this.street,
    this.city,
  });

  factory OrderFarm.fromJson(Map<String, dynamic> json) => OrderFarm(
    id: json['id']?.toString(),
    name: json['name'] as String?,
    phoneNumber: json['phone_number'] as String?,
    region: json['region'] as String?,
    street: json['street'] as String?,
    city: json['city'] as String?,
  );

  /// Human-readable location, skipping the parts the farm hasn't filled in.
  String? get location {
    final parts = [
      street,
      city,
      region,
    ].where((p) => p != null && p.isNotEmpty);
    return parts.isEmpty ? null : parts.join(', ');
  }

  @override
  List<Object?> get props => [id, name, phoneNumber, region, street, city];
}

/// The person a farm delivers to. Only ever present on the farm's own view.
class OrderCustomer extends Equatable {
  final String? name;
  final String? phoneNumber;

  const OrderCustomer({this.name, this.phoneNumber});

  factory OrderCustomer.fromJson(Map<String, dynamic> json) => OrderCustomer(
    name: json['name'] as String?,
    phoneNumber: json['phone_number'] as String?,
  );

  @override
  List<Object?> get props => [name, phoneNumber];
}

/// A postal address as returned on an order.
class OrderAddress extends Equatable {
  final String? label;
  final String? street;
  final String? city;
  final String? region;
  final String? postalCode;

  const OrderAddress({
    this.label,
    this.street,
    this.city,
    this.region,
    this.postalCode,
  });

  factory OrderAddress.fromJson(Map<String, dynamic> json) => OrderAddress(
    label: json['label'] as String?,
    street: json['street'] as String?,
    city: json['city'] as String?,
    region: json['region'] as String?,
    postalCode: json['postal_code'] as String?,
  );

  String get oneLine => [
    street,
    city,
    region,
    postalCode,
  ].where((p) => p != null && p.isNotEmpty).join(', ');

  @override
  List<Object?> get props => [label, street, city, region, postalCode];
}

/// The full order-detail payload, whichever role asked for it.
///
/// The backend decides what each role is allowed to see, and this model simply
/// carries whatever came back:
///
/// * a CUSTOMER gets [paymentSummary] and [farms] (who they bought from and
///   where that farm is);
/// * a FARM gets [customer] and [deliveryAddress] (who to call and where to
///   take it) and NO payment summary — [paymentSummary] is null.
///
/// Nothing here is computed in the app; render only what is present.
class OrderDetail extends Equatable {
  final OrdersModel order;
  final PaymentSummary? paymentSummary;
  final List<OrderFarm> farms;
  final OrderCustomer? customer;
  final OrderAddress? deliveryAddress;
  final List<OrderStatusEvent> timeline;

  /// The farm's own goods total. Present on the farm view instead of a
  /// payment summary.
  final double? itemsTotal;

  const OrderDetail({
    required this.order,
    this.paymentSummary,
    this.farms = const [],
    this.customer,
    this.deliveryAddress,
    this.timeline = const [],
    this.itemsTotal,
  });

  static List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) make) =>
      raw is List
      ? raw.whereType<Map<String, dynamic>>().map(make).toList()
      : const [];

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final order = json['order'] as Map<String, dynamic>? ?? json;
    final items = json['items'];
    final summary = json['payment_summary'];
    final customer = json['customer'];
    final address = json['delivery_address'];

    return OrderDetail(
      order: OrdersModel.fromJson({
        ...order,
        if (items != null) 'items': items,
      }),
      paymentSummary: summary is Map<String, dynamic>
          ? PaymentSummary.fromJson(summary)
          : null,
      farms: _list(json['farms'], OrderFarm.fromJson),
      customer: customer is Map<String, dynamic>
          ? OrderCustomer.fromJson(customer)
          : null,
      deliveryAddress: address is Map<String, dynamic>
          ? OrderAddress.fromJson(address)
          : null,
      timeline: _list(json['timeline'], OrderStatusEvent.fromJson),
      // NUMERIC columns arrive as strings — parse tolerantly.
      //   itemsTotal: (json['items_total'] as num?)?.toDouble(),
      itemsTotal: asDouble(json['items_total']),
    );
  }

  @override
  List<Object?> get props => [
    order,
    paymentSummary,
    farms,
    customer,
    deliveryAddress,
    timeline,
    itemsTotal,
  ];
}
