import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/store/store_controller.dart';

class StoreBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StoreController());
  }
}
