import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/widgets/counter_controller.dart';


class CounterBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CounterController());
  }
}