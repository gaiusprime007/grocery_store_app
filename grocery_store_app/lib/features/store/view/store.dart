import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/views/controllers/store/store_controller.dart';
import 'package:grocery_store_app/views/controllers/widgets/search_bar_controller.dart';
import 'package:grocery_store_app/views/widgets/animated_searchbar.dart';
import 'package:grocery_store_app/views/widgets/header.dart';
import 'package:grocery_store_app/views/widgets/product_card.dart';

import '../../../views/widgets/tabs.dart';

class StoreScreen extends StatelessWidget {
  StoreScreen({super.key});
  final searchController = Get.find<SearchBarController>();
  final controller = Get.find<StoreController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              forceMaterialTransparency: true,
              floating: true,
              snap: true,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 1,
              expandedHeight: 0, // No expanded height needed
              toolbarHeight: 100, // Height of your custom app bar
              flexibleSpace: Container(
                color: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 40, // For status bar
                    left: 16,
                    right: 16,
                    bottom: 8,
                  ),
                  child: Row(
                    // mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Container with Green Background
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              HeaderWidget(
                                label: 'Welcome,',
                                fontSize: 16,
                                fontColor: Colors.white.withOpacity(0.9),
                              ),

                              HeaderWidget(
                                label: 'Fresh & Healthy',
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                fontColor: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Notification Icon Container with Green Background
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.transparent, // Same green color
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                              child: IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.notifications_outlined),
                                color: AppColors.primary,
                                padding: const EdgeInsets.all(10),
                              ),
                            ),

                            //search icon
                            Obx(() {
                              if (Get.isRegistered<SearchBarController>()) {
                                final searchController =
                                    Get.find<SearchBarController>();

                                return Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: IconButton(
                                    onPressed: searchController.toggleSearch,
                                    icon: Icon(
                                      searchController.isExpanded.value
                                          ? Icons.close
                                          : Icons.search_outlined,
                                    ),
                                    color: AppColors.primary,
                                    padding: const EdgeInsets.all(10),
                                  ),
                                );
                              }
                              return Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    // The search bar will create the controller when it's built
                                    // This button will be updated once controller exists
                                  },
                                  icon: const Icon(Icons.search_outlined),
                                  color: AppColors.primary,
                                  padding: const EdgeInsets.all(10),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Obx(() {
              if (searchController.isExpanded.value) {
                return SliverToBoxAdapter(child: CustomAnimatedSearchBar());
              }
              return SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: CustomTabs(),
                ),
              );
            }),

            // Your main content
            SliverToBoxAdapter(
              child: Obx(() {
                if (controller.filteredProducts.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text('No products found'),
                    ),
                  );
                }
                return ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.filteredProducts.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final product = controller.filteredProducts[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        // horizontal: 15.0,
                        vertical: 5,
                      ),
                      child: GestureDetector(
                        onDoubleTap: () => controller.toggleFavorite,
                        onTap: () => Get.toNamed(RouteNames.productdDetails),
                        child: ProductCard(product: product, isDark: false),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
