import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/models/products/product_model.dart';
import 'package:grocery_store_app/views/controllers/store/store_controller.dart';
import 'package:grocery_store_app/views/widgets/badge.dart';
import 'package:grocery_store_app/views/widgets/button.dart';
import 'package:grocery_store_app/views/widgets/contact.dart';
import 'package:grocery_store_app/views/widgets/counter.dart';
import 'package:grocery_store_app/views/widgets/custom_back_button.dart';
import 'package:grocery_store_app/views/widgets/drag_indicator.dart';
import 'package:grocery_store_app/views/widgets/price.dart';
import 'package:grocery_store_app/views/widgets/review.dart';
import 'package:grocery_store_app/views/widgets/status.dart';
import 'package:grocery_store_app/views/widgets/unit.dart';

import '../../../views/widgets/header.dart';

class ProductDetailsScreen extends StatelessWidget {
  ProductDetailsScreen({super.key});

  final controller = Get.find<StoreController>();
  final int productId =
      Get.arguments ?? 1; // Get product ID from route arguments

  @override
  Widget build(BuildContext context) {
    // Get the product by ID
    final ProductModel product = controller.getProductDetails(productId);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // SliverAppBar with product image
              SliverAppBar(
                automaticallyImplyLeading: false,
                pinned: false,
                expandedHeight: 350,
                backgroundColor: Colors.transparent,
                snap: false,
                flexibleSpace: Stack(
                  fit: StackFit.expand,
                  children: [
                    FlexibleSpaceBar(
                      background: Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.network(
                            "https://via.placeholder.com/350x200",
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),

                    if (product.isOrganic!)
                      Positioned(
                        top: 60,
                        right: 20,
                        child: CustomBadge(label: 'Organic'),
                      ),
                  ],
                ),
              ),

              // Product content container
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag indicator
                        DragIndicatorWidget(),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            //food and farm name
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                HeaderWidget(
                                  label: product.name!,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: Colors.grey,
                                      size: 18,
                                    ),
                                    HeaderWidget(
                                      label: product.supplier!,
                                      fontSize: 16,
                                      fontColor: Colors.grey,
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            //status
                            Row(
                              children: [StatusWidget(status: product.status!)],
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Rating and price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            //PRice
                            Row(
                              children: [
                                PriceWidget(price: product.price!),
                                UnitWidget(unit: product.unit!),
                              ],
                            ),
                            RatingWidget(
                              ratings: product.ratings!.toStringAsFixed(1),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // Description
                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          product.description!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 30),
                        ContactWidget(),

                        const SizedBox(height: 40),

                        // Quantity selector
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Quantity',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            // Favorite button
                            // Obx(() {
                            //   final isFavorite =
                            //       controller
                            //           .getProductById(productId)
                            //           ?.isFavorite ??
                            //       product.isFavorite;
                            //   return IconButton(
                            //     onPressed: () {
                            //       controller.toggleFavorite(productId);
                            //     },
                            //     icon: Icon(
                            //       isFavorite
                            //           ? Icons.favorite
                            //           : Icons.favorite_border,
                            //       color: isFavorite ? Colors.red : Colors.grey,
                            //       size: 30,
                            //     ),
                            //   );
                            // }),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CounterWidget(),
                        const SizedBox(height: 50),

                        //Button
                        CustomButton(
                          adjustabeWidth: false,
                          onPressed: () {},
                          child: const Text(
                            'Add to Cart',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Back button
          Positioned(top: 50, left: 16, child: CustomBackButton()),
        ],
      ),
    );
  }

  // Helper methods for status display
}
