import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:get_it/get_it.dart';

import '../../constants/api_constants.dart';
import '../logging/api_log_interceptor.dart';
import '../session/session_bus.dart';
import '../storage/local_store.dart';

// Repositories
import '../../features/auth/data/auth_repository.dart';
import '../../features/store/data/product_repository.dart';
import '../../features/cart/data/cart_repository.dart';
import '../../features/checkout/data/checkout_repository.dart';
import '../../features/checkout/payment/payment_service.dart';
import '../../features/orders/data/order_repository.dart';
import '../../features/profile/data/address_repository.dart';
import '../../features/admin/data/admin_repository.dart';
import '../../features/admin/data/payout_repository.dart';

/// Service locator. Registers the single [ApiClient] (from the custom package)
/// and all repositories. BLoCs/Cubits are created per-route via `BlocProvider`,
/// each pulling its repository from here.
final GetIt sl = GetIt.instance;

Future<void> setupLocator() async {
  // ─── Local persistence (cache, flags) ─────────────────────────────────────
  final localStore = await LocalStore.init();
  sl.registerSingleton<LocalStore>(localStore);

  // ─── Networking (custom package owns auth + refresh-token logic) ───────────
  final api = ApiClient(
    config: ApiConfig(
      baseUrl: ApiConstants.baseUrl,
      // This backend issues a single JWT (no refresh endpoint in the spec),
      // so disable automatic refresh and treat an unrecoverable 401 as logout.
      refreshTokenPath: null,
      onAuthFailed: () => SessionBus.instance.expired(),
      defaultTimeout: const Duration(seconds: 30),
    ),
    tokenStorage: SharedPrefsTokenStorage(),
  );
  // Full request/response/error visibility through the app logger.
  api.addInterceptor(const ApiLogInterceptor());
  sl.registerSingleton<ApiClient>(api);

  // ─── Repositories ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(api: sl(), store: sl()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepository(api: sl(), store: sl()),
  );
  sl.registerLazySingleton<CartRepository>(() => CartRepository(api: sl()));
  sl.registerLazySingleton<OrderRepository>(() => OrderRepository(api: sl()));
  sl.registerLazySingleton<AddressRepository>(
    () => AddressRepository(api: sl()),
  );
  sl.registerLazySingleton<PaymentService>(() => PaymentService(api: sl()));
  sl.registerLazySingleton<CheckoutRepository>(
    () => CheckoutRepository(api: sl(), payment: sl()),
  );
  sl.registerLazySingleton<AdminRepository>(() => AdminRepository(api: sl()));
  sl.registerLazySingleton<PayoutRepository>(
    () => PayoutRepository(api: sl(), store: sl()),
  );
}
