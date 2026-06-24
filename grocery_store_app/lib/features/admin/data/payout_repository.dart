import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:uuid/uuid.dart';

import '../../../constants/api_constants.dart';
import '../../../core/storage/local_store.dart';
import '../../../models/payments/payout_method_model.dart';

/// Farmer payout (settlement) accounts.
///
/// **Frontend-complete, backend-ready.** The endpoints don't exist yet, so this
/// persists locally (LocalStore) as the source of truth and makes a best-effort
/// API call that is allowed to fail. When the backend ships `/payouts`, flip
/// [_remoteEnabled] / remove the local fallback — the model & shapes already
/// match `ApiConstants.payoutMethods`.
class PayoutRepository {
  PayoutRepository({required this.api, required this.store});

  final ApiClient api;
  final LocalStore store;
  final _uuid = const Uuid();

  static const _key = 'payout_methods';
  // The backend hasn't shipped these endpoints; keep remote best-effort only.
  static const bool _remoteEnabled = false;

  List<PayoutMethodModel> _read() {
    final raw = store.readJson(_key);
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(PayoutMethodModel.fromJson)
          .toList();
    }
    return [];
  }

  Future<void> _write(List<PayoutMethodModel> list) =>
      store.cacheJson(_key, list.map((e) => e.toJson()).toList());

  Future<List<PayoutMethodModel>> fetch() async {
    if (_remoteEnabled) {
      try {
        final res = await api.get(path: ApiConstants.payoutMethods);
        final data = res.data;
        final list = data is List ? data : (data?['data'] as List? ?? const []);
        final parsed = list
            .whereType<Map<String, dynamic>>()
            .map(PayoutMethodModel.fromJson)
            .toList();
        await _write(parsed);
        return parsed;
      } on ApiException {
        // fall through to local
      }
    }
    return _read();
  }

  Future<List<PayoutMethodModel>> add(PayoutMethodModel method) async {
    final list = _read();
    final makeDefault = method.isDefault || list.isEmpty;
    final created = method.copyWith(id: _uuid.v4(), isDefault: makeDefault);
    final next = [
      for (final m in list) makeDefault ? m.copyWith(isDefault: false) : m,
      created,
    ];
    await _write(next);
    if (_remoteEnabled) {
      try {
        await api.post(
          path: ApiConstants.payoutMethods,
          body: method.toJson(),
        );
      } on ApiException {/* best-effort */}
    }
    return next;
  }

  Future<List<PayoutMethodModel>> remove(String id) async {
    final next = _read().where((m) => m.id != id).toList();
    await _write(next);
    if (_remoteEnabled) {
      try {
        await api.delete(path: ApiConstants.payoutMethodById(id));
      } on ApiException {/* best-effort */}
    }
    return next;
  }

  Future<List<PayoutMethodModel>> setDefault(String id) async {
    final next = _read()
        .map((m) => m.copyWith(isDefault: m.id == id))
        .toList();
    await _write(next);
    return next;
  }
}
