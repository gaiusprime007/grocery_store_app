import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/auth/auth_controller.dart';
import 'package:grocery_store_app/views/controllers/auth/otp_controller.dart';

class OTPBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OtpController());
    Get.lazyPut(() => AuthController());
  }
}
