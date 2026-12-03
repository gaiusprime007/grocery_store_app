import 'package:equatable/equatable.dart';

import '../../core/utils/parse.dart';

/// Earnings for one window, with how it compares to the window before it.
///
/// "GH₵420 this week" means little alone; "GH₵420, up 18% on last week" is the
/// number a farm can act on — which is why the card shows the change rather
/// than the platform's cut.
class EarningsPeriod extends Equatable {
  final String key; // total | month | week | day
  final String label;
  final double net;
  final int orders;

  /// Percent change against the previous period. Null when there is nothing
  /// to compare against — "all time", or a previous period with no earnings.
  /// Growth from zero isn't a percentage, it's just new.
  final double? change;

  /// What the previous period earned, for context under the change.
  final double? previous;

  const EarningsPeriod({
    required this.key,
    required this.label,
    required this.net,
    required this.orders,
    this.change,
    this.previous,
  });

  factory EarningsPeriod.fromJson(Map<String, dynamic> json) => EarningsPeriod(
    key: json['key']?.toString() ?? '',
    label: json['label']?.toString() ?? '',
    net: asDouble(json['net']) ?? 0,
    orders: asInt(json['orders']) ?? 0,
    change: asDouble(json['change']),
    previous: asDouble(json['previous']),
  );

  bool get isUp => (change ?? 0) > 0;
  bool get isDown => (change ?? 0) < 0;

  @override
  List<Object?> get props => [key, net, orders, change];
}

/// The four windows the dashboard card swipes through, in order.
class FarmEarningsPeriods extends Equatable {
  final EarningsPeriod total;
  final EarningsPeriod month;
  final EarningsPeriod week;
  final EarningsPeriod day;

  const FarmEarningsPeriods({
    required this.total,
    required this.month,
    required this.week,
    required this.day,
  });

  List<EarningsPeriod> get all => [total, month, week, day];

  factory FarmEarningsPeriods.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    EarningsPeriod at(String k) => EarningsPeriod.fromJson(
      (data[k] as Map<String, dynamic>?) ?? const {},
    );
    return FarmEarningsPeriods(
      total: at('total'),
      month: at('month'),
      week: at('week'),
      day: at('day'),
    );
  }

  @override
  List<Object?> get props => [total, month, week, day];
}
