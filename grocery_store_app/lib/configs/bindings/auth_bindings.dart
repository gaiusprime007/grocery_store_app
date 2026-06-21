import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/auth/auth_controller.dart';
import 'package:grocery_store_app/views/controllers/profile_controller/profile_controller.dart';

class AuthBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController());
    // Get.lazyPut(() => AuthRepo(services: AuthServices()));
    Get.lazyPut(() => ProfileController());
  }
}
