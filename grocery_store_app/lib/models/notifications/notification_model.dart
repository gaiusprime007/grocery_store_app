import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';

/// What produced a notification. The feed is derived on the backend from
/// order status events and payment records — there is no notifications table.
enum NotificationKind { orderStatus, payment, unknown }

NotificationKind _kind(String? raw) => switch (raw) {
  'order_status' => NotificationKind.orderStatus,
  'payment' => NotificationKind.payment,
  _ => NotificationKind.unknown,
};

class NotificationModel extends Equatable {
  /// Composite id from the backend, e.g. `order_status:<uuid>` / `payment:<uuid>`.
  final String id;
  final NotificationKind kind;
  final String title;
  final String body;

  /// Extra colour on a status event ("Cancelled by customer"), when present.
  final String? note;

  final String? orderId;

  /// Short code the apps render, e.g. `ORD-91A5FB`.
  final String? orderCode;

  /// `pending`/`delivered`/… for an order, `success`/`failed`/… for a payment.
  final String? status;

  final String? reference;
  final double? amount;
  final String? method;
  final String? createdAt;
  final bool read;

  const NotificationModel({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.note,
    this.orderId,
    this.orderCode,
    this.status,
    this.reference,
    this.amount,
    this.method,
    this.createdAt,
    this.read = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id']?.toString() ?? '',
      kind: _kind(json['kind'] as String?),
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      note: json['note'] as String?,
      orderId: json['order_id']?.toString(),
      orderCode: json['order_code'] as String?,
      status: json['status'] as String?,
      reference: json['reference'] as String?,
      // NUMERIC arrives as a string from Postgres — parse tolerantly.
      amount: asDouble(json['amount']),
      method: json['method'] as String?,
      createdAt: json['created_at'] as String?,
      read: json['read'] == true,
    );
  }

  bool get isPayment => kind == NotificationKind.payment;
  bool get isFailure => status == 'failed' || status == 'cancelled';

  @override
  List<Object?> get props => [id, read, status, createdAt];
}
