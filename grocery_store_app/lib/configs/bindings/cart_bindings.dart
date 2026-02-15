import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/cart/cart_controller.dart';


class CartBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CartController());
  }
}