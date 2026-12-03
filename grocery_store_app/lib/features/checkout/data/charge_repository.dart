import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import 'fee_breakdown.dart';

/// Mobile money network Paystack accepts in Ghana.
enum MomoProvider { mtn, vodafone, airtelTigo }

extension MomoProviderX on MomoProvider {
  /// Paystack's provider code.
  String get code => switch (this) {
    MomoProvider.mtn => 'mtn',
    MomoProvider.vodafone => 'vod',
    MomoProvider.airtelTigo => 'atl',
  };

  String get label => switch (this) {
    MomoProvider.mtn => 'MTN Mobile Money',
    MomoProvider.vodafone => 'Vodafone Cash',
    MomoProvider.airtelTigo => 'AirtelTigo Money',
  };
}

/// Result of a `/charge` call — either terminal (`success`/`failed`) or a
/// step the UI must resolve next (a PIN/OTP/phone/birthday challenge, or an
/// offline `pending` mobile-money/bank-transfer wait).
class ChargeResult {
  final String reference;
  final String status;
  final String? displayText;
  final String? accountNumber;
  final String? accountName;
  final String? bankName;
  final String? accountExpiresAt;

  const ChargeResult({
    required this.reference,
    required this.status,
    this.displayText,
    this.accountNumber,
    this.accountName,
    this.bankName,
    this.accountExpiresAt,
  });

  factory ChargeResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return ChargeResult(
      reference: (data['reference'] ?? '').toString(),
      status: (data['status'] ?? '').toString(),
      displayText: data['display_text']?.toString(),
      accountNumber: data['account_number']?.toString(),
      accountName: data['account_name']?.toString(),
      bankName: data['bank_name']?.toString(),
      accountExpiresAt: data['account_expires_at']?.toString(),
    );
  }

  bool get isSuccess => status == 'success';
  bool get isFailed => status == 'failed';
  bool get needsPin => status == 'send_pin';
  bool get needsOtp => status == 'send_otp';
  bool get needsPhone => status == 'send_phone';
  bool get needsBirthday => status == 'send_birthday';
  bool get isPending => status == 'pending' || status == 'send_pending';
}

/// Native Paystack **Charge API** — the app collects card/mobile-money/bank
/// details in its own UI and forwards them to our backend, which relays to
/// Paystack directly (no hosted-checkout redirect). Card data is never
/// stored client-side beyond the single request.
class ChargeRepository {
  ChargeRepository({required this.api});

  final ApiClient api;

  // The app no longer tells the backend what to charge. It names the delivery
  // address; the backend prices the caller's own cart and returns/charges that
  // figure. Previously each of these sent a client-computed `amount`, which is
  // what let the quoted total and the charged total drift apart.
  Future<FeeBreakdown> estimate({
    required String addressId,
    required String fulfilment,
    required String method,
  }) async {
    final res = await api.post(
      path: ApiConstants.paymentEstimate,
      body: {
        'address_id': addressId,
        'fulfilment': fulfilment,
        'method': method,
      },
    );
    return FeeBreakdown.fromJson(res.asMap);
  }

  Future<ChargeResult> chargeCard({
    required String email,
    required String addressId,
    required String fulfilment,
    String? orderId,
    required String number,
    required String cvv,
    required String expiryMonth,
    required String expiryYear,
  }) async {
    final res = await api.post(
      path: ApiConstants.chargeCard,
      body: {
        'email': email,
        'address_id': addressId,
        'fulfilment': fulfilment,
        if (orderId != null) 'order_id': orderId,
        'card': {
          'number': number,
          'cvv': cvv,
          'expiry_month': expiryMonth,
          'expiry_year': expiryYear,
        },
      },
    );
    return ChargeResult.fromJson(res.asMap);
  }

  Future<ChargeResult> chargeMomo({
    required String email,
    required String addressId,
    required String fulfilment,
    String? orderId,
    required String phone,
    required MomoProvider provider,
  }) async {
    final res = await api.post(
      path: ApiConstants.chargeMomo,
      body: {
        'email': email,
        'address_id': addressId,
        'fulfilment': fulfilment,
        if (orderId != null) 'order_id': orderId,
        'phone': phone,
        'provider': provider.code,
      },
    );
    return ChargeResult.fromJson(res.asMap);
  }

  Future<ChargeResult> chargeBankTransfer({
    required String email,
    required String addressId,
    required String fulfilment,
    String? orderId,
  }) async {
    final res = await api.post(
      path: ApiConstants.chargeBankTransfer,
      body: {
        'email': email,
        'address_id': addressId,
        'fulfilment': fulfilment,
        if (orderId != null) 'order_id': orderId,
      },
    );
    return ChargeResult.fromJson(res.asMap);
  }

  Future<ChargeResult> submitPin(String reference, String pin) async {
    final res = await api.post(
      path: ApiConstants.chargeSubmitPin,
      body: {'reference': reference, 'pin': pin},
    );
    return ChargeResult.fromJson(res.asMap);
  }

  Future<ChargeResult> submitOtp(String reference, String otp) async {
    final res = await api.post(
      path: ApiConstants.chargeSubmitOtp,
      body: {'reference': reference, 'otp': otp},
    );
    return ChargeResult.fromJson(res.asMap);
  }

  Future<ChargeResult> submitPhone(String reference, String phone) async {
    final res = await api.post(
      path: ApiConstants.chargeSubmitPhone,
      body: {'reference': reference, 'phone': phone},
    );
    return ChargeResult.fromJson(res.asMap);
  }

  Future<ChargeResult> submitBirthday(String reference, String birthday) async {
    final res = await api.post(
      path: ApiConstants.chargeSubmitBirthday,
      body: {'reference': reference, 'birthday': birthday},
    );
    return ChargeResult.fromJson(res.asMap);
  }

  Future<ChargeResult> status(String reference) async {
    final res = await api.get(path: ApiConstants.chargeStatus(reference));
    return ChargeResult.fromJson(res.asMap);
  }
}
