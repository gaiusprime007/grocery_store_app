import 'package:flutter_api_services/flutter_api_services.dart';
import '../../../models/settlements/farm_transaction.dart';
import '../../../models/settlements/earnings_period.dart';

import '../../../constants/api_constants.dart';

/// A farm's earnings, taken from the backend settlement ledger.
///
/// These are amounts actually split to the farm at payment time — not an
/// estimate derived from order status, which is what the dashboard used to
/// show and which drifts from reality.
class FarmEarnings {
  final double gross;
  final double commission;
  final double net;
  final double netThisMonth;
  final int orderCount;

  /// Earnings sitting in the platform account because this farm has no payout
  /// account yet. The sale went through and the money is theirs — it just has
  /// nowhere to be sent until they add an account.
  final double netHeld;

  const FarmEarnings({
    this.gross = 0,
    this.commission = 0,
    this.net = 0,
    this.netThisMonth = 0,
    this.orderCount = 0,
    this.netHeld = 0,
  });

  factory FarmEarnings.fromJson(Map<String, dynamic> json) {
    double d(dynamic v) => double.tryParse('${v ?? 0}') ?? 0;
    return FarmEarnings(
      gross: d(json['gross']),
      commission: d(json['commission']),
      net: d(json['net']),
      netThisMonth: d(json['net_this_month']),
      orderCount: int.tryParse('${json['order_count'] ?? 0}') ?? 0,
      netHeld: d(json['net_held']),
    );
  }
}

class SettlementRepository {
  SettlementRepository({required this.api});

  final ApiClient api;

  Future<FarmEarnings> fetchEarnings() async {
    final res = await api.get(path: ApiConstants.settlementEarnings);
    final body = res.asMap;
    final data = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    return FarmEarnings.fromJson(data);
  }

  /// The four windows the dashboard card swipes through.
  Future<FarmEarningsPeriods> fetchPeriods() async {
    final res = await api.get(path: ApiConstants.settlementPeriods);
    return FarmEarningsPeriods.fromJson(res.asMap);
  }

  /// Settlement history for [period] — day | week | month | all.
  Future<List<FarmTransaction>> fetchTransactions({
    String period = 'all',
  }) async {
    final res = await api.get(
      path: ApiConstants.settlementTransactions(period),
    );
    final data = res.asMap['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(FarmTransaction.fromJson)
        .toList();
  }
}
