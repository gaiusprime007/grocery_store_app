import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/orders/orders_model.dart';
import '../payment/payment_service.dart';

/// Payment method accepted by `POST /checkout`.
enum PaymentMethod { card, bankTransfer, wallet }

extension PaymentMethodX on PaymentMethod {
  String get api => switch (this) {
    PaymentMethod.card => 'card',
    PaymentMethod.bankTransfer => 'bank_transfer',
    PaymentMethod.wallet => 'wallet',
  };

  String get label => switch (this) {
    PaymentMethod.card => 'Card (Paystack)',
    PaymentMethod.bankTransfer => 'Bank transfer',
    PaymentMethod.wallet => 'Wallet',
  };
}

/// Turns a cart into an order. For card payments this drives the
/// server-verified Paystack flow via [PaymentService]; the actual web-view
/// step is owned by the UI (the cubit emits a "needs payment" state).
class CheckoutRepository {
  CheckoutRepository({required this.api, required this.payment});

  final ApiClient api;
  final PaymentService payment;

  /// Places the order on the backend (`POST /checkout`).
  Future<OrdersModel> placeOrder({
    required String addressId,
    required PaymentMethod method,
    String? notes,
  }) async {
    final res = await api.post(
      path: ApiConstants.checkout,
      body: {
        'address_id': addressId,
        'payment_method': method.api,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    final data = res.data;
    final map = data is Map<String, dynamic>
        ? (data['data'] as Map<String, dynamic>? ?? data)
        : <String, dynamic>{};
    return OrdersModel.fromJson(map);
  }

  /// Initialize a Paystack transaction for card checkout.
  Future<PaymentInitResult> initializePayment({
    required String email,
    required num amount,
    String? orderId,
  }) {
    return payment.initialize(email: email, amount: amount, orderId: orderId);
  }

  /// Server-side verify a Paystack reference.
  Future<bool> verifyPayment(String reference) => payment.verify(reference);
}
