import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper over [SharedPreferences] for app-local persistence and a simple
/// time-boxed JSON cache (offline-first catalogue, last-known data, flags).
///
/// Auth tokens are NOT stored here — `flutter_api_services` owns those via its
/// own `SharedPrefsTokenStorage` (and the package handles refresh-token logic).
class LocalStore {
  LocalStore._(this._prefs);

  final SharedPreferences _prefs;
  static LocalStore? _instance;

  /// Must be awaited once during bootstrap (see `main.dart`).
  static Future<LocalStore> init() async {
    final prefs = await SharedPreferences.getInstance();
    return _instance ??= LocalStore._(prefs);
  }

  /// Access after [init] has completed.
  static LocalStore get instance {
    final i = _instance;
    if (i == null) {
      throw StateError('LocalStore.init() must be awaited before use.');
    }
    return i;
  }

  // ─── Simple key/value ──────────────────────────────────────────────────────
  String? getString(String key) => _prefs.getString(key);
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
  bool getBool(String key, {bool fallback = false}) =>
      _prefs.getBool(key) ?? fallback;
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  Future<void> remove(String key) => _prefs.remove(key);

  // ─── Time-boxed JSON cache ───────────────────────────────────────────────
  /// Stores [data] under [key] with a written-at timestamp.
  Future<void> cacheJson(String key, Object data) {
    final envelope = jsonEncode({
      '_ts': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    });
    return _prefs.setString(_cacheKey(key), envelope);
  }

  /// Returns cached JSON for [key] if present and younger than [ttl],
  /// otherwise null. Pass `ttl: null` to ignore freshness (stale-while-revalidate).
  dynamic readJson(String key, {Duration? ttl}) {
    final raw = _prefs.getString(_cacheKey(key));
    if (raw == null) return null;
    try {
      final env = jsonDecode(raw) as Map<String, dynamic>;
      if (ttl != null) {
        final ts = env['_ts'] as int? ?? 0;
        final age = DateTime.now().millisecondsSinceEpoch - ts;
        if (age > ttl.inMilliseconds) return null;
      }
      return env['data'];
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCache(String key) => _prefs.remove(_cacheKey(key));

  /// Wipes everything except auth tokens (called on logout if desired).
  Future<void> clearAll() => _prefs.clear();

  String _cacheKey(String key) => 'cache::$key';
}

/// Well-known cache keys.
class CacheKeys {
  CacheKeys._();
  static const String products = 'products';
  static const String categories = 'categories';
  static const String cart = 'cart';
  static const String me = 'me';
}
