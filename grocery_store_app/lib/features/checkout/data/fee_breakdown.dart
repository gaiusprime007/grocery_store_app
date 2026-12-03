import '../../../core/utils/parse.dart';

/// Customer-facing checkout total: Subtotal + Delivery + Paystack's
/// processing fee + our platform transaction charge. Computed server-side
/// (`POST /payments/estimate`) so the app never duplicates fee math.
class FeeBreakdown {
  final double subtotal;
  final double deliveryFee;
  final double paystackFee;
  final double platformFee;
  final double total;

  /// Farms in the basket that don't deliver to the chosen address. Non-empty
  /// means checkout will be refused until those items are removed or the
  /// address is changed — and no delivery is charged for them.
  final List<String> unavailableFarms;

  /// Farms whose share can't be split to them yet, because they have no
  /// payout account. Not a blocker: their money is held and released when
  /// they add one, so this is never shown to the customer — the farm is told
  /// instead, in its own app.
  final List<String> unpayableFarms;

  /// Farms in the basket that don't deliver to the chosen address, reported
  /// regardless of which fulfilment is selected. `unavailableFarms` goes
  /// quiet once pickup is chosen (nothing is being delivered); this one
  /// doesn't, so the delivery choice itself can be disabled.
  final List<String> deliveryBlockedFarms;

  /// Where a pickup order is collected from — one entry per farm in the
  /// basket. On pickup this, not the customer's address, is the address that
  /// matters, so the screen shows it in the address slot.
  final List<PickupLocation> pickupLocations;

  /// How each farm in the basket will be fulfilled. A basket spanning two
  /// farms is already two orders, so one can be delivered while the other is
  /// collected — this says which is which.
  final List<FarmFulfilment> farmPlan;

  const FeeBreakdown({
    required this.subtotal,
    required this.deliveryFee,
    required this.paystackFee,
    required this.platformFee,
    required this.total,
    this.unavailableFarms = const [],
    this.unpayableFarms = const [],
    this.deliveryBlockedFarms = const [],
    this.pickupLocations = const [],
    this.farmPlan = const [],
  });

  bool get deliverable => unavailableFarms.isEmpty;
  bool get payable => unpayableFarms.isEmpty;

  /// Whether delivery is possible for *any* farm in the basket — what each
  /// farm *can* do, not what this basket is doing. Reading it off the current
  /// plan meant choosing pickup made every farm look undeliverable, so the
  /// Delivery option greyed out and couldn't be chosen again.
  ///   farmPlan.any((f) => f.isDelivery)
  bool get deliveryAvailable =>
      farmPlan.isEmpty || farmPlan.any((f) => f.canDeliver);

  /// Farms being delivered to the customer's address.
  List<FarmFulfilment> get delivered =>
      farmPlan.where((f) => f.isDelivery).toList();

  /// Farms the customer collects from.
  List<FarmFulfilment> get collected =>
      farmPlan.where((f) => !f.isDelivery).toList();

  /// True when the basket does both at once.
  bool get isMixed => delivered.isNotEmpty && collected.isNotEmpty;

  factory FeeBreakdown.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    // NUMERIC values can arrive as strings from Postgres, so parse tolerantly
    // rather than casting — the same mismatch that broke the orders list.
    double d(dynamic v) => asDouble(v) ?? 0;
    return FeeBreakdown(
      subtotal: d(data['subtotal']),
      deliveryFee: d(data['delivery_fee']),
      paystackFee: d(data['paystack_fee']),
      platformFee: d(data['platform_fee']),
      total: d(data['total']),
      unavailableFarms: _names(data['unavailable_farms']),
      unpayableFarms: _names(data['unpayable_farms']),
      deliveryBlockedFarms: _names(data['delivery_unavailable_farms']),
      farmPlan: (data['farm_plan'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(FarmFulfilment.fromJson)
          .toList(),
      pickupLocations: (data['pickup_locations'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PickupLocation.fromJson)
          .toList(),
    );
  }

  static List<String> _names(dynamic raw) => (raw as List? ?? const [])
      .whereType<Map<String, dynamic>>()
      .map((f) => (f['farm_name'] ?? '').toString())
      .where((n) => n.isNotEmpty)
      .toList();
}

/// A farm's collection point for a pickup order.
class PickupLocation {
  final String farmName;
  final String? location;
  final String? phone;

  const PickupLocation({required this.farmName, this.location, this.phone});

  factory PickupLocation.fromJson(Map<String, dynamic> json) => PickupLocation(
    farmName: (json['farm_name'] ?? 'The farm').toString(),
    location: (json['location'] as String?)?.trim().isEmpty ?? true
        ? null
        : json['location'].toString(),
    phone: (json['phone'] as String?)?.trim().isEmpty ?? true
        ? null
        : json['phone'].toString(),
  );
}

/// One farm's half of the basket: delivered, or collected from the farm.
class FarmFulfilment {
  final String farmName;
  final String fulfilment; // delivery | pickup
  final double deliveryFee;
  final String? location;
  final String? phone;

  /// Whether this farm delivers to the chosen address at all — independent
  /// of what is happening on this order.
  final bool canDeliver;

  /// True when the customer asked for delivery and this farm doesn't serve
  /// the address — so pickup is the fallback, not their choice.
  final bool forcedPickup;

  const FarmFulfilment({
    required this.farmName,
    required this.fulfilment,
    this.deliveryFee = 0,
    this.location,
    this.phone,
    this.canDeliver = true,
    this.forcedPickup = false,
  });

  bool get isDelivery => fulfilment == 'delivery';

  factory FarmFulfilment.fromJson(Map<String, dynamic> json) {
    String? text(dynamic v) {
      final s = v?.toString().trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    return FarmFulfilment(
      farmName: (json['farm_name'] ?? 'The farm').toString(),
      fulfilment: (json['fulfilment'] ?? 'delivery').toString(),
      deliveryFee: asDouble(json['delivery_fee']) ?? 0,
      location: text(json['location']),
      phone: text(json['phone']),
      canDeliver: json['can_deliver'] != false,
      forcedPickup: json['forced_pickup'] == true,
    );
  }
}
