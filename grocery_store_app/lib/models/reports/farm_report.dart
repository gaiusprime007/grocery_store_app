import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';

/// A farm the signed-in customer has bought from — the only farms they can
/// report. A report is about a transaction that happened, so the list comes
/// from their own order history rather than from the catalogue.
class ReportableFarm extends Equatable {
  final String sellerId;
  final String farmName;
  final String? phone;
  final int orderCount;
  final String? lastOrderAt;

  const ReportableFarm({
    required this.sellerId,
    required this.farmName,
    this.phone,
    this.orderCount = 0,
    this.lastOrderAt,
  });

  factory ReportableFarm.fromJson(Map<String, dynamic> json) => ReportableFarm(
    sellerId: json['seller_id']?.toString() ?? '',
    farmName: json['farm_name']?.toString() ?? 'Farm',
    phone: json['phone_number']?.toString(),
    orderCount: asInt(json['order_count']) ?? 0,
    lastOrderAt: json['last_order_at']?.toString(),
  );

  @override
  List<Object?> get props => [sellerId, farmName, orderCount];
}

/// One of the customer's orders with that farm, offered as proof.
class ReportableOrder extends Equatable {
  final String id;
  final String? createdAt;
  final double total;
  final String? status;

  const ReportableOrder({
    required this.id,
    this.createdAt,
    this.total = 0,
    this.status,
  });

  /// The short code both apps show.
  String get code {
    final clean = id.replaceAll('-', '');
    if (clean.isEmpty) return 'ORD';
    return 'ORD-${clean.substring(0, clean.length.clamp(0, 6)).toUpperCase()}';
  }

  factory ReportableOrder.fromJson(Map<String, dynamic> json) =>
      ReportableOrder(
        id: json['id']?.toString() ?? '',
        createdAt: json['created_at']?.toString(),
        total: asDouble(json['total']) ?? 0,
        status: json['status']?.toString(),
      );

  @override
  List<Object?> get props => [id, total, status];
}

/// A report the customer has already filed.
class FarmReport extends Equatable {
  final String id;
  final String farmName;
  final String reason;
  final String? details;
  final String? evidenceUrl;
  final String status; // open | reviewing | resolved | dismissed
  final String? createdAt;

  const FarmReport({
    required this.id,
    required this.farmName,
    required this.reason,
    this.details,
    this.evidenceUrl,
    this.status = 'open',
    this.createdAt,
  });

  factory FarmReport.fromJson(Map<String, dynamic> json) => FarmReport(
    id: json['id']?.toString() ?? '',
    farmName: json['farm_name']?.toString() ?? 'Farm',
    reason: json['reason']?.toString() ?? '',
    details: json['details']?.toString(),
    evidenceUrl: json['evidence_url']?.toString(),
    status: json['status']?.toString() ?? 'open',
    createdAt: json['created_at']?.toString(),
  );

  @override
  List<Object?> get props => [id, status, reason];
}
