import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/views/controllers/store/store_controller.dart';

class CustomTabs extends StatelessWidget {
  CustomTabs({super.key});
  final controller = Get.find<StoreController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Row(
          children: [
            for (var tab in [
              'All',
              'Veges',
              'Diary',
              'Grains',
              'Meat',
              'Seafood',
            ])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  showCheckmark: false,
                  label: Text(
                    tab.capitalizeFirst!,
                    style: TextStyle(
                      color: controller.selectedTab.value == tab
                          ? Colors.white
                          : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  selected: controller.selectedTab.value == tab ? true : false,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.grey[200],
                  onSelected: (_) => controller.switchTab(tab),
                  side: BorderSide(color: Colors.transparent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
