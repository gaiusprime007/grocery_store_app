import 'package:get/get.dart';
import 'package:grocery_store_app/configs/bindings/auth_bindings.dart';
import 'package:grocery_store_app/configs/bindings/cart_bindings.dart';
import 'package:grocery_store_app/configs/bindings/counter_bindings.dart';
import 'package:grocery_store_app/configs/bindings/otp_bindings.dart';
import 'package:grocery_store_app/configs/bindings/search_bindings.dart';
import 'package:grocery_store_app/configs/bindings/splash_bindings.dart';
import 'package:grocery_store_app/configs/bindings/store_bindings.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/views/screens/auth/login.dart';
import 'package:grocery_store_app/views/screens/auth/register.dart';
import 'package:grocery_store_app/views/screens/auth/splash_screen.dart';
import 'package:grocery_store_app/views/screens/auth/verify_otp.dart';
import 'package:grocery_store_app/views/screens/profile/profile.dart';
import 'package:grocery_store_app/views/screens/cart/cart.dart';
import 'package:grocery_store_app/views/screens/mainshell/mainshell.dart';
import 'package:grocery_store_app/views/screens/orders/orders.dart';
import 'package:grocery_store_app/views/screens/store/product_details.dart';
import 'package:grocery_store_app/views/screens/store/store.dart';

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
      bindings: [SearchBarBindings(), StoreBindings()],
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
      bindings: [SearchBarBindings(), StoreBindings()],
      page: () => ProfileScreen(),
      transition: Transition.cupertino,
    ),
  ];
}
