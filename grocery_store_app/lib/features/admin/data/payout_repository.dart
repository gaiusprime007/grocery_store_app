import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../core/storage/local_store.dart';
import '../../../models/payments/payout_bank.dart';
import '../../../models/payments/payout_method_model.dart';

/// Farm payout (settlement) accounts — where a farm's sale proceeds are paid.
///
/// NOTE: This is money **out** to the farm, never a customer's card. Customer
/// payment details are handled by Paystack and are never stored here.
///
/// Server-backed via `/payouts` (guarded by `sellerOnly` and scoped to the
/// authenticated seller). This previously cached to a **device-wide**
/// LocalStore key with no per-user scoping, which meant a customer's saved
/// payout details were shown under a farm account signed in on the same
/// device. There is deliberately no local fallback now: financial account
/// details must come from the server, scoped to the signed-in user, or not
/// at all.
class PayoutRepository {
  PayoutRepository({required this.api, required this.store});

  final ApiClient api;
  final LocalStore store;

  /// Legacy device-wide cache key. Cleared on first load so the leaked
  /// records from the old implementation don't linger on existing installs.
  static const _legacyKey = 'payout_methods';
  bool _purgedLegacy = false;

  Future<void> _purgeLegacyCache() async {
    if (_purgedLegacy) return;
    _purgedLegacy = true;
    // The old implementation wrote via cacheJson(), which namespaces the key.
    await store.clearCache(_legacyKey);
    await store.remove(_legacyKey);
  }

  List<PayoutMethodModel> _parse(ApiResponse res) {
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map<String, dynamic>
              ? (data['data'] ?? data['payouts'] ?? data['payout_methods'])
              : null);
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(PayoutMethodModel.fromJson)
        .toList();
  }

  Future<List<PayoutMethodModel>> fetch() async {
    await _purgeLegacyCache();
    final res = await api.get(path: ApiConstants.payoutMethods);
    return _parse(res);
  }

  Future<List<PayoutMethodModel>> add(PayoutMethodModel method) async {
    await api.post(path: ApiConstants.payoutMethods, body: method.toJson());
    return fetch();
  }

  Future<List<PayoutMethodModel>> remove(String id) async {
    await api.delete(path: ApiConstants.payoutMethodById(id));
    return fetch();
  }

  Future<List<PayoutMethodModel>> setDefault(String id) async {
    await api.patch(path: ApiConstants.payoutMethodDefault(id));
    return fetch();
  }

  /// The banks / networks Paystack can pay into, for the given `type`
  /// ("bank" or "mobile_money").
  Future<List<PayoutBank>> banks(String type) async {
    final res = await api.get(path: ApiConstants.payoutBanks(type));
    final data = res.data;
    final list = data is List
        ? data
        : (data is Map<String, dynamic> ? data['data'] : null);
    if (list is! List) return const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(PayoutBank.fromJson)
        .toList();
  }

  /// Asks Paystack who owns [accountNumber] at [bankCode].
  ///
  /// Throws [ApiException] with Paystack's own message (422) when the account
  /// can't be matched — which is the thing the farm needs to read.
  Future<String> resolveAccountName({
    required String accountNumber,
    required String bankCode,
    required String type,
  }) async {
    final res = await api.post(
      path: ApiConstants.payoutResolve,
      // `type` matters: a momo number and a bank account resolve through
      // different channels at the gateway, and both kinds share one code list.
      body: {
        'account_number': accountNumber,
        'bank_code': bankCode,
        'type': type,
      },
    );
    final data = res.asMap['data'];
    if (data is Map && data['account_name'] != null) {
      return data['account_name'].toString();
    }
    return '';
  }
}
