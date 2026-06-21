import 'package:get/get.dart';
import 'package:grocery_store_app/configs/bindings/auth_bindings.dart';
import 'package:grocery_store_app/configs/bindings/cart_bindings.dart';
import 'package:grocery_store_app/configs/bindings/counter_bindings.dart';
import 'package:grocery_store_app/configs/bindings/otp_bindings.dart';
import 'package:grocery_store_app/configs/bindings/profile_bindings.dart';
import 'package:grocery_store_app/configs/bindings/search_bindings.dart';
import 'package:grocery_store_app/configs/bindings/splash_bindings.dart';
import 'package:grocery_store_app/configs/bindings/store_bindings.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/features/auth/views/login.dart';
import 'package:grocery_store_app/features/auth/views/register.dart';
import 'package:grocery_store_app/features/auth/views/splash_screen.dart';
import 'package:grocery_store_app/features/auth/views/verify_otp.dart';
import 'package:grocery_store_app/views/screens/profile/edit_profile.dart';
import 'package:grocery_store_app/views/screens/profile/help_support.dart';
import 'package:grocery_store_app/views/screens/profile/order_history.dart';
import 'package:grocery_store_app/views/screens/profile/payment_method.dart';
import 'package:grocery_store_app/views/screens/profile/profile.dart';
import 'package:grocery_store_app/views/screens/cart/cart.dart';
import 'package:grocery_store_app/views/screens/mainshell/mainshell.dart';
import 'package:grocery_store_app/views/screens/orders/orders.dart';
import 'package:grocery_store_app/views/screens/profile/settings.dart';
import 'package:grocery_store_app/features/store/view/product_details.dart';
import 'package:grocery_store_app/features/store/view/store.dart';

class AppRoutes {
  static final appRoutes = <GetPage>[
    GetPage(
      name: RouteNames.splashScreen,
      binding: SplashBindings(),
      page: () => SplashScreen(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.login,
      // binding: SplashBindings(),
      page: () => LoginScreen(),
      transition: Transition.cupertino,
      binding: AuthBindings(),
    ),

    GetPage(
      name: RouteNames.register,
      page: () => RegisterScreen(),
      transition: Transition.cupertino,
      binding: AuthBindings(),
    ),

    GetPage(
      name: RouteNames.verifyOtp,
      binding: OTPBindings(),
      page: () => VerifyOtpScreen(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.mainshell,
      bindings: [SearchBarBindings(), StoreBindings(), ProfileBindings()],
      page: () => Mainshell(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.store,
      bindings: [
        SearchBarBindings(),
        StoreBindings(),
        CartBinding(),
        CounterBinding(),
      ],
      page: () => StoreScreen(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.productdDetails,
      bindings: [StoreBindings(), CartBinding(), CounterBinding()],
      page: () => ProductDetailsScreen(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.cart,
      bindings: [
        SearchBarBindings(),
        StoreBindings(),
        CartBinding(),
        CounterBinding(),
      ],
      page: () => CartScreen(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.orders,
      bindings: [SearchBarBindings(), StoreBindings()],
      page: () => OrdersScreen(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.profile,
      bindings: [SearchBarBindings(), StoreBindings(), ProfileBindings()],
      page: () => ProfileScreen(),
      transition: Transition.cupertino,
    ),

    GetPage(
      name: RouteNames.editProfile,
      bindings: [ProfileBindings()],
      page: () => EditProfileScreen(),
      transition: Transition.cupertino,
    ),
    GetPage(name: RouteNames.orderHistory, page: () => OrderHistory()),
    GetPage(name: RouteNames.paymentMethod, page: () => PaymentMethodScreen()),
    GetPage(name: RouteNames.helpAndSupport, page: () => HelpSupportScreen()),
    GetPage(name: RouteNames.setting, page: () => SettingsScreen()),
  ];
}
