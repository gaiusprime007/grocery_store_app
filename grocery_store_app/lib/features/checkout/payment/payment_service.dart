import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../core/config/app_config.dart';

/// Raised when the Paystack keys/URLs in [AppConfig] haven't been filled in yet.
class PaymentNotConfigured implements Exception {
  const PaymentNotConfigured();
  @override
  String toString() =>
      'Payment is not configured. Fill in AppConfig.paystackPublicKey and the '
      'payment initialize/verify paths.';
}

/// Result of asking the backend to create a Paystack transaction.
class PaymentInitResult {
  final String authorizationUrl;
  final String reference;
  final String? accessCode;

  const PaymentInitResult({
    required this.authorizationUrl,
    required this.reference,
    this.accessCode,
  });

  factory PaymentInitResult.fromJson(Map<String, dynamic> json) {
    // Accept both flat and Paystack-style `{ data: { authorization_url } }`.
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return PaymentInitResult(
      authorizationUrl:
          (data['authorization_url'] ?? data['authorizationUrl'] ?? '')
              .toString(),
      reference: (data['reference'] ?? json['reference'] ?? '').toString(),
      accessCode: (data['access_code'] ?? data['accessCode'])?.toString(),
    );
  }
}

/// Industry-standard **server-verified** Paystack flow:
///
///   1. [initialize] — backend creates the transaction, returns an
///      `authorization_url` + `reference`.
///   2. UI opens the `authorization_url` in a web view (see [PaystackWebView]).
///   3. [verify] — backend confirms the `reference` against Paystack's verify
///      API / webhook. Only a server-verified success is trusted.
///
/// The endpoints + public key live in [AppConfig] and are intentionally blank
/// until you plug them in.
class PaymentService {
  PaymentService({required this.api});

  final ApiClient api;

  bool get isConfigured => AppConfig.isPaymentConfigured;

  /// Ask the backend to initialize a Paystack transaction.
  Future<PaymentInitResult> initialize({
    required String email,
    required num amount,
    String? orderId,
    Map<String, dynamic>? metadata,
  }) async {
    if (AppConfig.paymentInitializePath.isEmpty) {
      throw const PaymentNotConfigured();
    }
    final res = await api.post(
      path: AppConfig.paymentInitializePath,
      body: {
        'email': email,
        // Paystack expects the smallest currency unit (kobo/pesewas).
        'amount': (amount * 100).round(),
        if (orderId != null) 'order_id': orderId,
        if (AppConfig.paymentCallbackUrl.isNotEmpty)
          'callback_url': AppConfig.paymentCallbackUrl,
        if (metadata != null) 'metadata': metadata,
      },
    );
    return PaymentInitResult.fromJson(res.asMap);
  }

  /// Server-side verification of a completed transaction.
  Future<bool> verify(String reference) async {
    if (AppConfig.paymentVerifyPath.isEmpty) {
      throw const PaymentNotConfigured();
    }
    final res = await api.post(
      path: AppConfig.paymentVerifyPath,
      body: {'reference': reference},
    );
    final body = res.asMap;
    final data = body['data'] is Map<String, dynamic>
        ? body['data'] as Map<String, dynamic>
        : body;
    final status = (data['status'] ?? body['status'])?.toString().toLowerCase();
    return res.isSuccess && (body['success'] == true || status == 'success');
  }
}
