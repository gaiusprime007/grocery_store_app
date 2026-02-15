// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_store_app/constants/app_colors.dart';
// import 'package:grocery_store_app/routes/route_names.dart';
// import 'package:grocery_store_app/views/widgets/button.dart';
// import 'package:grocery_store_app/views/widgets/header.dart';

// class CartScreen extends StatelessWidget {
//   const CartScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//     return Scaffold(
//       appBar: AppBar(
//         title: Column(
//           children: [
//             HeaderWidget(label: 'My Cart'),
//             HeaderWidget(label: '0 items', fontSize: 16),
//           ],
//         ),
//       ),
//       backgroundColor: AppColors.background,
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15.0),
//         child: Center(
//           child: Column(
//             children: [
//               SizedBox(height: 40),
//               Container(
//                 padding: EdgeInsets.all(15),
//                 width: width * 0.6,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.grey.shade200,
//                 ),
//                 child: Icon(
//                   Icons.shopping_cart_outlined,
//                   size: 70,
//                   color: AppColors.primary,
//                 ),
//               ),
//               SizedBox(height: 10),
//               HeaderWidget(label: 'Your cart is empty', fontSize: 18),
//               SizedBox(height: 10),
//               HeaderWidget(
//                 label: 'Start adding fresh products from local farms ',
//                 fontSize: 16,
//               ),
//               SizedBox(height: 50),

//               CustomButton(
//                 width: width * 0.5,
//                 onPressed: () {
//                   Get.offAllNamed(RouteNames.store);
//                 },
//                 child: HeaderWidget(
//                   label: 'Browse Product',
//                   fontSize: 16,
//                   fontColor: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/views/controllers/cart/cart_controller.dart';
import 'package:grocery_store_app/views/widgets/button.dart';
import 'package:grocery_store_app/views/widgets/cart_tile.dart';
import 'package:grocery_store_app/views/widgets/header.dart';


class CartScreen extends StatelessWidget {
 CartScreen({super.key});
  final cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Column(
          children: [
            HeaderWidget(label: 'My Cart'),
            HeaderWidget(
              label: '${cartController.totalItems.value} ${cartController.totalItems.value == 1 ? 'item' : 'items'}',
              fontSize: 16,
              fontColor: Colors.grey,
            ),
          ],
        )),
        actions: [
          Obx(() {
            if (cartController.cartItems.isNotEmpty) {
              return IconButton(
                onPressed: () {
                  cartController.clearCartWithConfirmation(context);
                },
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Clear Cart',
              );
            }
            return const SizedBox();
          }),
        ],
      ),
      backgroundColor: AppColors.background,
      body: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return _buildEmptyCart(context, width);
        } else {
          return _buildCartWithItems(context, cartController);
        }
      }),
    );
  }
  
  Widget _buildEmptyCart(BuildContext context, double width) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              width: width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade200,
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 70,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            HeaderWidget(
              label: 'Your cart is empty',
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: HeaderWidget(
                label: 'Start adding fresh products from local farms',
                fontSize: 16,
                fontColor: Colors.grey,
                // textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),
            CustomButton(
              width: width * 0.6,
              onPressed: () {
                Get.offAllNamed(RouteNames.store);
              },
              child: HeaderWidget(
                label: 'Browse Products',
                fontSize: 16,
                fontColor: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCartWithItems(BuildContext context, CartController cartController) {
    return Column(
      children: [
        // Cart Items List
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: ListView.separated(
              padding: const EdgeInsets.only(top: 15, bottom: 15),
              itemCount: cartController.cartItems.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final cartItem = cartController.cartItems[index];
                return CartTileWidget(cartItem: cartItem);
              },
            ),
          ),
        ),
        
        // Checkout Summary
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Order Summary
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Subtotal',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  Obx(() => Text(
                    '\$${cartController.totalAmount.value.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 8),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shipping',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  Obx(() => Text(
                    cartController.totalAmount.value >= 50
                        ? 'FREE'
                        : '\$${cartController.getShippingCost().toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 8),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tax (8%)',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  Obx(() => Text(
                    '\$${cartController.getTaxAmount().toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
                ],
              ),
              
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              
              // Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Obx(() => Text(
                    '\$${cartController.getFinalTotal().toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  )),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Free shipping notice
              Obx(() {
                if (cartController.totalAmount.value < 50) {
                  final remaining = 50 - cartController.totalAmount.value;
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_shipping, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Add \$${remaining.toStringAsFixed(2)} more for FREE shipping!',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox();
              }),
              
              const SizedBox(height: 20),
              
              // Checkout Button
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  onPressed: () {
                    cartController.checkout();
                  },
                  // backgroundColor: AppColors.primary,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                      const SizedBox(width: 10),
                      HeaderWidget(
                        label: 'Proceed to Checkout',
                        fontSize: 16,
                        fontColor: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 10),
              
              // Continue Shopping Button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Get.offAllNamed(RouteNames.store);
                  },
                  child: HeaderWidget(
                    label: 'Continue Shopping',
                    fontSize: 16,
                    fontColor: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}