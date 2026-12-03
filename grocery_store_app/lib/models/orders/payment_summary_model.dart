import 'package:equatable/equatable.dart';

/// The four money lines the customer sees, exactly as the backend stored them
/// on the order.
///
/// The app never adds these up or derives any of them — the order row is the
/// record of what was actually charged, so what is rendered here always
/// matches what Paystack took:
///
///   total = subtotal + deliveryFee + serviceFee + transactionFee
///
/// * [deliveryFee]    — set by the farm
/// * [serviceFee]     — the platform's charge
/// * [transactionFee] — Paystack's processing fee
///
/// Customers only. A farm's order view has no payment summary at all.
class PaymentSummary extends Equatable {
  final double subtotal;
  final double deliveryFee;
  final double serviceFee;
  final double transactionFee;
  final double total;
  final String currency;
  final String? status;
  final String? method;
  final String? reference;

  /// What cancelling would return, while cancelling is still possible. The
  /// platform holds the money until the farm confirms, so a cancellation is a
  /// refund — minus the fees the payment already cost to take.
  final RefundBreakdown? refundPreview;

  /// The refund that was actually made, once an order has been cancelled.
  final OrderRefund? refund;

  const PaymentSummary({
    this.subtotal = 0,
    this.deliveryFee = 0,
    this.serviceFee = 0,
    this.transactionFee = 0,
    this.total = 0,
    this.currency = 'GHS',
    this.status,
    this.method,
    this.reference,
    this.refundPreview,
    this.refund,
  });

  static double _d(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

  factory PaymentSummary.fromJson(Map<String, dynamic> json) {
    return PaymentSummary(
      subtotal: _d(json['subtotal']),
      deliveryFee: _d(json['delivery_fee']),
      // Falls back to the older key names the estimate endpoint also returns.
      serviceFee: _d(json['service_fee'] ?? json['platform_fee']),
      transactionFee: _d(json['transaction_fee'] ?? json['paystack_fee']),
      total: _d(json['total']),
      currency: json['currency'] as String? ?? 'GHS',
      status: json['status'] as String?,
      method: json['method'] as String?,
      reference: json['reference'] as String?,
      refundPreview: json['refund_preview'] is Map<String, dynamic>
          ? RefundBreakdown.fromJson(json['refund_preview'])
          : null,
      refund: json['refund'] is Map<String, dynamic>
          ? OrderRefund.fromJson(json['refund'])
          : null,
    );
  }

  @override
  List<Object?> get props => [
    subtotal,
    deliveryFee,
    serviceFee,
    transactionFee,
    total,
    currency,
    status,
    method,
    reference,
    refundPreview,
    refund,
  ];
}

/// What a cancellation would give back, and what it wouldn't.
class RefundBreakdown extends Equatable {
  final double orderTotal;
  final double gatewayFee;
  final double platformFee;
  final double withheld;
  final double amount;

  const RefundBreakdown({
    this.orderTotal = 0,
    this.gatewayFee = 0,
    this.platformFee = 0,
    this.withheld = 0,
    this.amount = 0,
  });

  factory RefundBreakdown.fromJson(Map<String, dynamic> json) =>
      RefundBreakdown(
        orderTotal: PaymentSummary._d(json['order_total']),
        gatewayFee: PaymentSummary._d(json['gateway_fee']),
        platformFee: PaymentSummary._d(json['platform_fee']),
        withheld: PaymentSummary._d(json['withheld']),
        amount: PaymentSummary._d(json['amount']),
      );

  @override
  List<Object?> get props => [orderTotal, withheld, amount];
}

/// A refund that has been made on a cancelled order.
class OrderRefund extends Equatable {
  final double amount;
  final double withheld;

  /// pending | processed | failed
  final String status;

  final String? createdAt;

  const OrderRefund({
    this.amount = 0,
    this.withheld = 0,
    this.status = 'pending',
    this.createdAt,
  });

  factory OrderRefund.fromJson(Map<String, dynamic> json) => OrderRefund(
    amount: PaymentSummary._d(json['amount']),
    withheld: PaymentSummary._d(json['withheld']),
    status: json['status']?.toString() ?? 'pending',
    createdAt: json['created_at']?.toString(),
  );

  bool get isDone => status == 'processed';

  @override
  List<Object?> get props => [amount, withheld, status];
}
