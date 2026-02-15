import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/auth/auth_controller.dart';

class AuthBindings extends Bindings {
  @override
  void dependencies() {
      Get.lazyPut(() => AuthController());
  }
}
