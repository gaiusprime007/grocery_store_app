/// Constants for API-related operations — Farm House grocery backend.
///
/// Verified against the live OpenAPI spec at
/// https://gauis-ecom-backend.onrender.com/api/docs
///
/// Field naming on this API is **snake_case** and ids are **string UUIDs**.
class ApiConstants {
  ApiConstants._();

  // ─── Base URL ──────────────────────────────────────────────────────────────
  /// Temporarily hosted on Render. (Cold-starts may take ~30–60s on free tier.)
  static const String baseUrl = 'https://gauis-ecom-backend.onrender.com';

  // Local development alternatives:
  // static const String baseUrl = 'http://10.0.2.2:3000';   // Android emulator
  // static const String baseUrl = 'http://127.0.0.1:3000';  // iOS simulator / desktop

  // ─── Auth (phone_number + OTP → single JWT token) ───────────────────────────
  static const String requestOtp = '/auth/request-otp'; // { phone_number }
  static const String verifyOtp = '/auth/verify-otp'; //   { phone_number, otp }

  // ─── Users ───────────────────────────────────────────────────────────────
  static const String currentUser = '/users/me';

  // ─── Catalogue ─────────────────────────────────────────────────────────────
  static const String products = '/products'; // ?category_id&page&limit
  static String productById(String id) => '/products/$id';
  static const String categories = '/categories';

  // ─── Cart ────────────────────────────────────────────────────────────────
  static const String cart = '/cart';
  static const String cartItems = '/cart/items'; // POST { product_id, quantity }
  static String cartItem(String itemId) => '/cart/items/$itemId';

  // ─── Checkout & Orders ─────────────────────────────────────────────────────
  static const String checkout = '/checkout'; // { address_id, payment_method, notes }
  static const String orders = '/orders';
  static String orderById(String id) => '/orders/$id';

  // ─── Addresses ─────────────────────────────────────────────────────────────
  static const String addresses = '/addresses';
  static String addressById(String id) => '/addresses/$id';
  static String addressDefault(String id) => '/addresses/$id/default';

  // ─── Admin ───────────────────────────────────────────────────────────────
  static const String adminProducts = '/products/admin/all';
  static String adminProductById(String id) => '/products/admin/$id';

  static String adminCategoryById(String id) => '/categories/$id';

  static const String adminInventory = '/inventory/admin';
  static String adminInventoryByProduct(String productId) =>
      '/inventory/admin/$productId';

  static const String adminOrders = '/orders/admin/all';
  static String adminOrderById(String id) => '/orders/admin/$id';

  // ─── Health ──────────────────────────────────────────────────────────────
  static const String health = '/health';

  // ─── Frontend-ahead-of-backend (endpoints the backend will add) ────────────
  // These are wired in the app now; repositories fall back to local storage so
  // the UI is fully functional for the demo until the backend ships them.

  /// Optional dedicated registration endpoint. If absent, the unified
  /// request-otp / verify-otp flow already creates the account.
  static const String register = '/auth/register'; // TODO(backend)

  /// Update the signed-in user's profile (first/last name, email).
  static const String updateProfile = '/users/me'; // PATCH — TODO(backend)

  /// Farmer/admin payout (settlement) accounts — where sale proceeds are paid.
  /// Customer cards are NEVER stored (Paystack handles that for compliance).
  static const String payoutMethods = '/payouts'; // TODO(backend)
  static String payoutMethodById(String id) => '/payouts/$id';
}
