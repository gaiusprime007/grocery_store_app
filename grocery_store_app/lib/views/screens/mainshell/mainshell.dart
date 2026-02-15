import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/store/store_controller.dart';
import 'package:grocery_store_app/views/screens/profile/profile.dart';
import 'package:grocery_store_app/views/screens/cart/cart.dart';
import 'package:grocery_store_app/views/screens/orders/orders.dart';
import 'package:grocery_store_app/views/screens/store/store.dart';
import 'package:grocery_store_app/views/widgets/bottom_navbar.dart';

class Mainshell extends StatelessWidget {
  Mainshell({super.key});

  final controller = Get.find<StoreController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        return Stack(
          children: [
            IndexedStack(
              index: controller.currentNavTabIndex.value,
              children: [
                StoreScreen(),
                CartScreen(),
                OrdersScreen(),
                ProfileScreen(),
              ],
            ),
            Positioned(bottom: 20, child: FloatingBottomNavbar()),
          ],
        );
      }),
    );
  }
}
