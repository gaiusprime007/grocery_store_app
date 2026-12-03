import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';

/// One settlement in a farm's history — what a single order earned it.
class FarmTransaction extends Equatable {
  final String id;
  final String? orderId;
  final double gross;
  final double commission;
  final double delivery;
  final double net;

  /// settled | reversed — a reversed settlement is a cancelled order whose
  /// earnings were taken back, so history shows it but earnings don't count it.
  final String status;

  /// split | transferred | pending | held | failed
  final String payoutState;

  final String? orderStatus;
  final String? paymentReference;
  final String? paymentMethod;
  final String? createdAt;
  final List<String> itemNames;

  const FarmTransaction({
    required this.id,
    this.orderId,
    this.gross = 0,
    this.commission = 0,
    this.delivery = 0,
    this.net = 0,
    this.status = 'settled',
    this.payoutState = 'split',
    this.orderStatus,
    this.paymentReference,
    this.paymentMethod,
    this.createdAt,
    this.itemNames = const [],
  });

  bool get isReversed => status == 'reversed';

  String get itemsLabel {
    if (itemNames.isEmpty) return 'Order';
    if (itemNames.length == 1) return itemNames.first;
    return '${itemNames.first} +${itemNames.length - 1} more';
  }

  factory FarmTransaction.fromJson(Map<String, dynamic> json) =>
      FarmTransaction(
        id: json['id']?.toString() ?? '',
        orderId: json['order_id']?.toString(),
        gross: asDouble(json['gross']) ?? 0,
        commission: asDouble(json['commission']) ?? 0,
        delivery: asDouble(json['delivery']) ?? 0,
        net: asDouble(json['net']) ?? 0,
        status: json['status']?.toString() ?? 'settled',
        payoutState: json['payout_state']?.toString() ?? 'split',
        orderStatus: json['order_status']?.toString(),
        paymentReference: json['payment_reference']?.toString(),
        paymentMethod: json['payment_method']?.toString(),
        createdAt: json['created_at']?.toString(),
        itemNames: (json['item_names'] as List? ?? const [])
            .map((e) => e?.toString() ?? '')
            .where((e) => e.isNotEmpty)
            .toList(),
      );

  @override
  List<Object?> get props => [id, net, status, payoutState, createdAt];
}
