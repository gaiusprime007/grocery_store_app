import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/models/cart/cart_items_model.dart';
import 'package:grocery_store_app/views/controllers/cart/cart_controller.dart';
import 'package:grocery_store_app/views/widgets/counter.dart';
import 'package:grocery_store_app/views/widgets/header.dart';
import 'package:grocery_store_app/views/widgets/price.dart';


class CartTileWidget extends StatelessWidget {
  final CartItemsModel cartItem;
CartTileWidget({
    super.key,
    required this.cartItem,
  });
  final cartController = Get.find<CartController>();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: NetworkImage(cartItem.product!.imageUrl!),
                fit: BoxFit.cover,
              ),
            ),
            child: cartItem.product!.isOrganic!
                ? Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Organic',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                : null,
          ),
          
          const SizedBox(width: 12),
          
          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product name and farm
                HeaderWidget(
                  label: cartItem.product!.name!,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: HeaderWidget(
                        label: cartItem.product!.supplier!,
                        fontSize: 14,
                        fontColor: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                // Price and Quantity controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Price
                    PriceWidget(price: cartItem.totalPrice),
                    
                    // Counter with delete option
                    Row(
                      children: [
                        // Counter Widget
                        CounterWidget(
                          initialValue: cartItem.quantity,
                          minusButtonColor: Colors.red.shade500,
                          plusButtonColor: Colors.green.shade600,
                          onValueChanged: (value) {
                            cartController.updateQuantity(cartItem.product!.id!, value);
                          },
                        ),

                        const SizedBox(width: 8),

                        // Delete button
                        IconButton(
                          onPressed: () {
                            cartController.removeFromCartWithConfirmation(
                              cartItem.product!.id!, 
                              context
                            );
                          },
                          icon: Icon(
                            Icons.delete_outlined,
                            color: AppColors.error,
                            size: 22,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),

                // Unit price
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '\$${cartItem.product!.price!.toStringAsFixed(2)} per ${cartItem.product!.unit!}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}