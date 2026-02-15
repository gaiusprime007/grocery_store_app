import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/views/controllers/widgets/search_bar_controller.dart';

class CustomAnimatedSearchBar extends StatelessWidget {
  final String hintText;
  final Function(String)? onSearch;

  const CustomAnimatedSearchBar({
    super.key,
    this.hintText = 'Search...',
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final controller = Get.put(SearchBarController());

    // Listen to text changes if callback provided
    if (onSearch != null) {
      controller.textController.addListener(() {
        onSearch!(controller.textController.text);
      });
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: AnimatedBuilder(
        animation: controller.animationController,
        builder: (context, child) {
          return GestureDetector(
            onTap: () {
              if (!controller.isExpanded.value) {
                controller.expand();
              }
            },
            child: Container(
              width: controller.widthAnimation.value,
              height: 50,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary),
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(
                  controller.borderRadiusAnimation.value,
                ),
                // boxShadow: [
                //   BoxShadow(
                //     color: Colors.black.withOpacity(0.1),
                //     blurRadius: 20,
                //     offset: const Offset(0, 5),
                //   ),
                // ],
              ),
              child: Stack(
                children: [
                  // Search input field (visible when expanded)
                  if (controller.isExpanded.value)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, right: 56),
                      child: TextField(
                        cursorColor: Colors.grey.shade500,
                        controller: controller.textController,
                        focusNode: controller.focusNode,
                        decoration: InputDecoration(
                          hintText: hintText,
                          border: InputBorder.none,
                          hintStyle: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 16,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                  // // Search icon (transforms into close button)
                  // Positioned(
                  //   right: 0,
                  //   child: Container(
                  //     width: 56,
                  //     height: 56,
                  //     decoration: BoxDecoration(
                  //       color: AppColors.primary,
                  //       shape: BoxShape.circle,
                  //     ),
                  //     child: Center(
                  //       child: Transform.scale(
                  //         scale: controller.iconScaleAnimation.value,
                  //         child: Icon(
                  //           Icons.search,
                  //           color: Colors.white,
                  //           size: 24,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  // // Close button (appears when expanded)
                  // if (controller.isExpanded.value)
                  //   Positioned(
                  //     right: 0,
                  //     child: GestureDetector(
                  //       onTap: controller.collapse,
                  //       child: Container(
                  //         width: 56,
                  //         height: 56,
                  //         decoration: const BoxDecoration(
                  //           color: AppColors.primary,
                  //           shape: BoxShape.circle,
                  //         ),
                  //         child: const Center(
                  //           child: Icon(
                  //             Icons.close,
                  //             color: Colors.white,
                  //             size: 24,
                  //           ),
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
