import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';


class SearchBarController extends GetxController implements TickerProvider {
  final RxBool isExpanded = false.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  // Configuration
  final double iconSize;
  final double barHeight;
  final String hintText;
  final Function(String)? onSearch;

  SearchBarController({
    this.iconSize = 24,
    this.barHeight = 56,
    this.hintText = 'Search products...',
    this.onSearch,
  });

  late AnimationController animationController;
  late Animation<double> widthAnimation;
  late Animation<double> borderRadiusAnimation;
  late Animation<double> iconScaleAnimation;
  // late Animation<Color?> backgroundColorAnimation;

  @override
  void onInit() {
    super.onInit();
    initializeAnimation();

    // Listen to text changes
    textController.addListener(() {
      searchQuery.value = textController.text;
      if (onSearch != null) {
        onSearch!(textController.text);
      }
    });

    // Listen to focus changes
    focusNode.addListener(() {
      if (!focusNode.hasFocus &&
          textController.text.isEmpty &&
          isExpanded.value) {
        toggleSearch();
      }
    });
  }

  void initializeAnimation() {
    animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // Width animation: from button size (56) to full width
    widthAnimation =
        Tween<double>(
          begin: 56,
          end: Get.width - 32, // Full width minus padding
        ).animate(
          CurvedAnimation(
            parent: animationController,
            curve: Curves.fastOutSlowIn,
          ),
        );

    // Border radius animation: from circle to pill shape
    borderRadiusAnimation =
        Tween<double>(
          begin: 28, // Full circle (56/2)
          end: 28, // Keep pill shape
        ).animate(
          CurvedAnimation(
            parent: animationController,
            curve: Curves.fastOutSlowIn,
          ),
        );

    // Icon scale animation: icon shrinks and fades
    iconScaleAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeIn),
    );

    // Background color animation
    // backgroundColorAnimation =
    //     ColorTween(begin: AppColors.primary, end: Colors.white).animate(
    //       CurvedAnimation(
    //         parent: animationController,
    //         curve: Curves.easeInOutBack,
    //       ),
    //     );
  }

  void toggleSearch() {
    if (isExpanded.value) {
      collapse();
    } else {
      expand();
    }
  }

  void expand() {
    isExpanded.value = true;
    animationController.forward();
    // Slight delay to let animation start before focusing
    Future.delayed(const Duration(milliseconds: 200), () {
      focusNode.requestFocus();
    });
  }

  void collapse() {
    isExpanded.value = false;
    animationController.reverse();
    textController.clear();
    focusNode.unfocus();
  }

  void clearSearch() {
    textController.clear();
  }

  // Getter for TickerProvider
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);

  @override
  void onClose() {
    animationController.dispose();
    textController.dispose();
    focusNode.dispose();
    super.onClose();
  }
}
