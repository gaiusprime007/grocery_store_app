import 'dart:async';
import 'package:get/get.dart';
import '../../../routes/route_names.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    splashImageTimer();
  }

  void splashImageTimer() {
    Timer(const Duration(seconds: 3), () => Get.offAllNamed(RouteNames.login));
  }

}
