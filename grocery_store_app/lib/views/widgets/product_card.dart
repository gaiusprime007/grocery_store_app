import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/views/controllers/cart/cart_controller.dart';
import 'package:grocery_store_app/views/controllers/store/store_controller.dart';

import '../../models/products/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final bool isDark;

  ProductCard({super.key, required this.product, this.isDark = false});

  final controller = Get.find<StoreController>();
  final cartController = Get.find<CartController>();
  @override
  Widget build(BuildContext context) {
    final available = product.status!.toLowerCase() == 'in stock';
    final screenHeight = MediaQuery.of(context).size.height;

    // final isInCart = cartController.isProductInCart(product.id);
    // final cartQuantity = cartController.getProductQuantity(product.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: screenHeight * 0.47,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼 Image with status and favorite
            Stack(
              children: [
                Container(
                  height: screenHeight * 0.3,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(product.imageUrl!),
                      fit: BoxFit.cover,
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                ),

                // Status badge
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: available
                          ? (isDark
                                ? Colors.green.shade900.withOpacity(0.8)
                                : Colors.green.shade100)
                          : (isDark
                                ? Colors.red.shade900.withOpacity(0.8)
                                : Colors.red.shade100),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.status!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: available
                            ? (isDark
                                  ? Colors.green.shade300
                                  : Colors.green.shade800)
                            : (isDark
                                  ? Colors.red.shade300
                                  : Colors.red.shade800),
                      ),
                    ),
                  ),
                ),

                // Organic badge
                if (product.isOrganic!)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark
                            ? Colors.green.shade900.withOpacity(0.8)
                            : Colors.green.shade100),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.eco,
                            size: 14,
                            color: isDark
                                ? Colors.green.shade300
                                : Colors.green.shade800,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Organic',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.green.shade300
                                  : Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Favorite button
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: GestureDetector(
                    onTap: () => controller.toggleFavorite(product.id!),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        product.isFavorite!
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 20,
                        color: product.isFavorite!
                            ? Colors.red
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // 📋 Product Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                product.name!,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                            Text(
                              '${product.ratings!} ⭐',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? Colors.amber.shade300
                                    : Colors.amber.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.supplier!,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.grey[400] : Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),

                    // Price and Add to Cart
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\u20B5${product.price!.toStringAsFixed(2)} / ${product.unit}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.green.shade300
                                : Colors.green.shade700,
                          ),
                        ),

                        // IconButton(
                        //   color: available
                        //       ? Colors.green.shade700
                        //       : Colors.grey,
                        //   onPressed: available
                        //       ? () {
                        //           if (!cartController.isProductInCart(
                        //             product.id,
                        //           )) {
                        //             cartController.addToCart(product);
                        //             Get.snackbar(
                        //               'Added to Cart',
                        //               'Added ${product.name} to your cart',
                        //               snackPosition: SnackPosition.BOTTOM,
                        //             );
                        //           } else {
                        //             Get.snackbar(
                        //               'Failed',
                        //               'Unable to add ${product.name} to your cart',
                        //               snackPosition: SnackPosition.BOTTOM,
                        //             );
                        //           }
                        //           // Add to cart functionality
                        //         }
                        //       : null,
                        //   icon: Icon(Icons.shopping_cart_outlined),
                        // ),
                        IconButton(
                          onPressed: available
                              ? () {
                                  // Add to cart functionality
                                  cartController.addToCart(product);

                                  // Optional: Show success message
                                  Get.snackbar(
                                    'Added to Cart',
                                    'Added ${product.name} to your cart',
                                    snackPosition: SnackPosition.BOTTOM,
                                    duration: const Duration(seconds: 2),
                                  );
                                }
                              : null,
                          icon: Icon(
                            Icons.shopping_cart_outlined,
                            color: available
                                ? (isDark
                                      ? Colors.green.shade300
                                      : Colors.green.shade700)
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
