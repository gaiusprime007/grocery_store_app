import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/features/checkout/data/fee_breakdown.dart';

/// A basket spanning two farms is two orders, so one can be delivered while
/// the other is collected. The quote says which is which, and the checkout
/// screen shows an address for each half.
void main() {
  final mixed = FeeBreakdown.fromJson({
    'data': {
      'subtotal': 50,
      'delivery_fee': 10,
      'paystack_fee': 1,
      'platform_fee': 1,
      'total': 62,
      'farm_plan': [
        {
          'farm_name': 'Green Valley Farms',
          'fulfilment': 'delivery',
          'delivery_fee': 10,
        },
        {
          'farm_name': 'Green Acres - East Legon',
          'fulfilment': 'pickup',
          'delivery_fee': 0,
          'location': 'East Legon, Accra',
          'phone': '+233241110002',
          'forced_pickup': true,
        },
      ],
    },
  });

  test(
    'a mixed basket keeps delivery available for the farm that delivers',
    () {
      expect(mixed.isMixed, isTrue);
      expect(mixed.deliveryAvailable, isTrue);
      expect(mixed.delivered.single.farmName, 'Green Valley Farms');
      expect(mixed.collected.single.farmName, 'Green Acres - East Legon');
      expect(mixed.collected.single.forcedPickup, isTrue);
      expect(mixed.collected.single.location, 'East Legon, Accra');
      // Only the delivering farm's fee is charged.
      expect(mixed.deliveryFee, 10);
    },
  );

  test('choosing pickup does not disable delivery', () {
    // Same farms, but the customer has chosen pickup: everything is being
    // collected, yet delivery is still something they can switch back to.
    final pickedUp = FeeBreakdown.fromJson({
      'data': {
        'total': 52,
        'delivery_fee': 0,
        'farm_plan': [
          {
            'farm_name': 'Green Valley Farms',
            'fulfilment': 'pickup',
            'can_deliver': true,
            'delivery_fee': 0,
          },
        ],
      },
    });

    expect(pickedUp.deliveryAvailable, isTrue);
    expect(pickedUp.delivered, isEmpty);
    expect(pickedUp.collected.single.forcedPickup, isFalse);
  });

  test('delivery is only unavailable when no farm delivers', () {
    final allPickup = FeeBreakdown.fromJson({
      'data': {
        'total': 20,
        'farm_plan': [
          {
            'farm_name': 'A',
            'fulfilment': 'pickup',
            'can_deliver': false,
            'forced_pickup': true,
          },
        ],
      },
    });
    expect(allPickup.deliveryAvailable, isFalse);
    expect(allPickup.isMixed, isFalse);
  });
}
