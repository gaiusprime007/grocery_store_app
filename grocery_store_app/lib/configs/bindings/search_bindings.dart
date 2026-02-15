import 'package:get/get.dart';
import '../../views/controllers/widgets/search_bar_controller.dart';

class SearchBarBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SearchBarController());
  }
}
