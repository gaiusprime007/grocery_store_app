/// App-wide configuration & environment knobs.
///
/// ⚠️ FILL THESE IN — they are intentionally left blank.
/// The Paystack flow is fully wired for **server-verified** payments:
///   app → backend initialize → Paystack checkout → backend verify → place order.
/// Leaving the values blank keeps the app compiling and the rest of checkout testable.
class AppConfig {
  AppConfig._();

  // ─── Paystack ──────────────────────────────────────────────────────────────
  /// Your Paystack public key, e.g. `pk_test_xxx` / `pk_live_xxx`.
  static const String paystackPublicKey = '';

  /// Backend endpoint that creates a Paystack transaction and returns an
  /// `authorization_url` + `reference`. e.g. `/payments/initialize`.
  static const String paymentInitializePath = '';

  /// Backend endpoint that verifies a Paystack `reference` server-side
  /// (against Paystack's verify API / webhook). e.g. `/payments/verify`.
  static const String paymentVerifyPath = '';

  /// The callback/redirect URL Paystack returns to after payment. The in-app
  /// web view watches for this prefix to know payment finished.
  /// e.g. `https://gauis-ecom-backend.onrender.com/payments/callback`.
  static const String paymentCallbackUrl = '';

  /// True only when every payment value above is configured.
  static bool get isPaymentConfigured =>
      paystackPublicKey.isNotEmpty &&
      paymentInitializePath.isNotEmpty &&
      paymentVerifyPath.isNotEmpty;

  // ─── Role gating ───────────────────────────────────────────────────────────
  /// JSON field on `/users/me` (or JWT claim) that carries the user role once
  /// the backend exposes it. Expected values: `admin` | `customer`.
  static const String adminRoleClaim = 'role';

  /// The value of [adminRoleClaim] that means "admin / farm-store owner".
  static const String adminRoleValue = 'admin';

  /// DEV ONLY — force a role regardless of the backend response. Now that the
  /// backend returns a real `role` on /users/me, keep this `null` so routing
  /// follows the signed-in account. Set `'admin'` or `'customer'` only to demo.
  static const String? devForceRole = null;

  // ─── Caching ───────────────────────────────────────────────────────────────
  /// How long cached catalogue data (products/categories) stays fresh.
  static const Duration catalogueCacheTtl = Duration(minutes: 30);
}
