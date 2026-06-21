import 'package:get/instance_manager.dart';
import 'package:grocery_store_app/views/controllers/profile_controller/profile_controller.dart';

class ProfileBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileController());
  }
}
