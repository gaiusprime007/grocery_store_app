/// Constants for API-related operations — Farm House grocery backend.
///
/// Verified against the live OpenAPI spec at
/// https://gauis-ecom-backend.onrender.com/api/docs
///
/// Field naming on this API is **snake_case** and ids are **string UUIDs**.
class ApiConstants {
  ApiConstants._();

  // ─── Base URL ──────────────────────────────────────────────────────────────
  /// LOCAL TESTING — the Express backend runs on port 4000.
  /// (Port 5000 is taken by macOS AirPlay Receiver / Control Center.)
  /// - iOS simulator / macOS / web:  http://localhost:4000
  /// - Android emulator:             http://10.0.2.2:4000
  /// - Physical device:              http://YOUR-MAC-LAN-IP:4000
  ///
  /// A physical phone can't reach `localhost` — that resolves to the phone
  /// itself, so every request fails with a SocketException ("No internet
  /// connection"). It needs this Mac's LAN address, which the simulator can
  /// also use, so one value serves both.
  ///
  /// Override without editing this file when the Wi-Fi network (and so the
  /// Mac's IP) changes:
  ///   flutter run --dart-define=API_BASE_URL=http://192.168.x.y:4000
  //   static const String baseUrl = 'http://localhost:4000';
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.100.202:4000',
  );

  // Deployed (Render) — swap back for staging/production:
  // static const String baseUrl = 'https://gauis-ecom-backend.onrender.com';

  // ─── Auth (phone_number + OTP → single JWT token) ───────────────────────────
  static const String requestOtp = '/auth/request-otp'; // { phone_number }
  static const String verifyOtp = '/auth/verify-otp'; //   { phone_number, otp }

  // ─── Users ───────────────────────────────────────────────────────────────
  static const String currentUser = '/users/me';

  // ─── Catalogue ─────────────────────────────────────────────────────────────
  static const String products = '/products'; // ?category_id&page&limit
  static String productById(String id) => '/products/$id';
  static const String categories = '/categories';

  // ─── Reviews & ratings ───────────────────────────────────────────────────
  /// List reviews + rating summary (GET) / submit a review (POST, requires a
  /// verified purchase — the backend returns 403 otherwise).
  static String productReviews(String productId) =>
      '/products/$productId/reviews';

  /// The signed-in user's own review for a product (GET / DELETE).
  static String myProductReview(String productId) =>
      '/products/$productId/reviews/me';

  // ─── Cart ────────────────────────────────────────────────────────────────
  static const String cart = '/cart';
  static const String cartItems =
      '/cart/items'; // POST { product_id, quantity }
  static String cartItem(String itemId) => '/cart/items/$itemId';

  // ─── Checkout & Orders ─────────────────────────────────────────────────────
  static const String checkout =
      '/checkout'; // { address_id, payment_method, notes }
  static const String orders = '/orders';

  // ─── Notifications (derived feed: order status + payment events) ──────────
  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsReadAll = '/notifications/read-all';

  /// Dismiss one notification — it leaves the panel.
  static String notificationRead(String id) => '/notifications/$id/read';

  /// Server-Sent Events: live order-status and payment updates.
  static const String notificationsStream = '/notifications/stream';
  static String orderById(String id) => '/orders/$id';

  /// Customer-initiated cancellation. The backend refuses this once the farm
  /// has confirmed the order.
  static String cancelOrder(String id) => '/orders/$id/cancel';

  // ─── Delivery areas (a farm prices where it delivers) ───────────────────
  static const String deliveryRegions = '/delivery/regions';
  static const String deliveryZones = '/delivery/zones';
  static String deliveryZoneById(String id) => '/delivery/zones/$id';

  // ─── Addresses ─────────────────────────────────────────────────────────────
  static const String addresses = '/addresses';
  static String addressById(String id) => '/addresses/$id';
  static String addressDefault(String id) => '/addresses/$id/default';

  // ─── Admin ───────────────────────────────────────────────────────────────
  /// LIST is `/admin/all`; CREATE is `/admin` (no `/all`) — posting to
  /// `/admin/all` 404s, which is why product creation used to silently fail.
  static const String adminProducts = '/products/admin/all';
  static const String adminProductCreate = '/products/admin';
  static String adminProductById(String id) => '/products/admin/$id';

  static String adminCategoryById(String id) => '/categories/$id';

  static const String adminInventory = '/inventory/admin';
  static String adminInventoryByProduct(String productId) =>
      '/inventory/admin/$productId';

  /// Relative stock change. The bare product path is a GET-only route, so
  /// PATCHing it returned Express's HTML 404 — which then failed to parse as
  /// JSON ("DOCTYPE" error) every time stock was nudged up or down.
  static String adminInventoryAdjust(String productId) =>
      '/inventory/admin/$productId/adjust';

  static const String adminOrders = '/orders/admin/all';
  static String adminOrderById(String id) => '/orders/admin/$id';

  /// Status changes live on a `/status` sub-path — PATCHing the bare order id 404s.
  static String adminOrderStatus(String id) => '/orders/admin/$id/status';

  // ─── Payments (native Paystack Charge API — own UI) ─────────────────────────
  static const String paymentEstimate = '/payments/estimate';
  static const String chargeCard = '/payments/charge/card';
  static const String chargeMomo = '/payments/charge/momo';
  static const String chargeBankTransfer = '/payments/charge/bank-transfer';
  static const String chargeSubmitPin = '/payments/charge/submit-pin';
  static const String chargeSubmitOtp = '/payments/charge/submit-otp';
  static const String chargeSubmitPhone = '/payments/charge/submit-phone';
  static const String chargeSubmitBirthday = '/payments/charge/submit-birthday';
  static String chargeStatus(String reference) =>
      '/payments/charge/$reference/status';

  // ─── Media (product images + video) ─────────────────────────────────────
  /// Multipart upload, repeatable field `files`. Returns uploaded descriptors.
  static const String mediaUpload = '/media/upload';
  static String mediaByKey(String key) => '/media/$key';

  // ─── Settlements (farm earnings ledger) ─────────────────────────────────
  static const String settlementEarnings = '/settlements/earnings';
  static const String settlements = '/settlements';

  /// Earnings for total / month / week / day, each with its change.
  static const String settlementPeriods = '/settlements/earnings/periods';

  /// Settlement history, filtered by ?period=day|week|month|all.
  static String settlementTransactions(String period) =>
      '/settlements/transactions?period=$period';

  // ─── Health ──────────────────────────────────────────────────────────────
  static const String health = '/health';

  // ─── Frontend-ahead-of-backend (endpoints the backend will add) ────────────
  // These are wired in the app now; repositories fall back to local storage so
  // the UI is fully functional for the demo until the backend ships them.

  /// Optional dedicated registration endpoint. If absent, the unified
  /// request-otp / verify-otp flow already creates the account.
  static const String register = '/auth/register'; //

  /// Update the signed-in user's profile (first/last name, email).
  static const String updateProfile = '/users/me'; // PATCH

  /// Farm payout (settlement) accounts — where sale proceeds are paid.
  /// Customer cards are NEVER stored (Paystack handles that for compliance).
  /// Live on the backend, guarded by `sellerOnly` and scoped to the caller.
  static const String payoutMethods = '/payouts';
  static String payoutMethodById(String id) => '/payouts/$id';
  static String payoutMethodDefault(String id) => '/payouts/$id/default';

  /// Banks / mobile-money networks a payout account can belong to.
  static String payoutBanks(String type) => '/payouts/banks?type=$type';

  /// Paystack name lookup — who owns an account number.
  static const String payoutResolve = '/payouts/resolve';

  // ─── Reporting a farm ────────────────────────────────────────────────────
  static const String reports = '/reports';

  /// Only the farms this customer has ordered from.
  static const String reportableFarms = '/reports/farms';

  /// That customer's orders with one farm, to attach as proof.
  static String reportableOrders(String sellerId) =>
      '/reports/farms/$sellerId/orders';

  static const String myReports = '/reports/mine';
}
