// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class CounterController extends GetxController {
//   // Reactive variables
//   final RxInt count = 1.obs;
//   final RxDouble buttonSize = 36.0.obs;
//   final Rx<Color> minusButtonColor = Colors.red.obs;
//   final Rx<Color> plusButtonColor = Colors.green.obs;
//   final Rx<Color> iconColor = Colors.white.obs;
  
//   // Callback function
//   Function(int)? onValueChanged;
  
//   // Initialize with custom values
//   void initialize({
//     int initialValue = 1,
//     double? buttonSizeValue,
//     Color? minusColor,
//     Color? plusColor,
//     Color? iconColorValue,
//     Function(int)? valueChangedCallback,
//   }) {
//     count.value = initialValue;
//     if (buttonSizeValue != null) buttonSize.value = buttonSizeValue;
//     if (minusColor != null) minusButtonColor.value = minusColor;
//     if (plusColor != null) plusButtonColor.value = plusColor;
//     if (iconColorValue != null) iconColor.value = iconColorValue;
//     onValueChanged = valueChangedCallback;
//   }
  
//   // Increment counter
//   void increment() {
//     count.value++;
//     onValueChanged?.call(count.value);
//   }
  
//   // Decrement counter
//   void decrement() {
//     if (count.value > 1) {
//       count.value--;
//       onValueChanged?.call(count.value);
//     }
//   }
  
//   // Reset counter
//   void reset({int value = 1}) {
//     count.value = value;
//     onValueChanged?.call(count.value);
//   }
  
//   // Set counter value directly
//   void setValue(int value) {
//     if (value >= 1) {
//       count.value = value;
//       onValueChanged?.call(count.value);
//     }
//   }
  
//   // Check if decrement is enabled
//   bool get canDecrement => count.value > 1;
  
//   // Get current color for minus button
//   Color get currentMinusColor => canDecrement ? minusButtonColor.value : Colors.grey;
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CounterController extends GetxController {
  // Reactive variables
  final RxInt count = 1.obs;
  final RxDouble buttonSize = 36.0.obs;
  
  // Use simple Rx variables for colors (not Rx<Color>)
  final Rx<Color> _minusButtonColor = Colors.red.obs;
  final Rx<Color> _plusButtonColor = Colors.green.obs;
  final Rx<Color> _iconColor = Colors.white.obs;
  
  // Getter methods that return Color (not Rx<Color>)
  Color get minusButtonColor => _minusButtonColor.value;
  Color get plusButtonColor => _plusButtonColor.value;
  Color get iconColor => _iconColor.value;
  
  // Callback function
  Function(int)? onValueChanged;
  
  // Initialize with custom values
  void initialize({
    int initialValue = 1,
    double? buttonSizeValue,
    Color? minusColor,
    Color? plusColor,
    Color? iconColorValue,
    Function(int)? valueChangedCallback,
  }) {
    count.value = initialValue;
    if (buttonSizeValue != null) buttonSize.value = buttonSizeValue;
    if (minusColor != null) _minusButtonColor.value = minusColor;
    if (plusColor != null) _plusButtonColor.value = plusColor;
    if (iconColorValue != null) _iconColor.value = iconColorValue;
    onValueChanged = valueChangedCallback;
  }
  
  // Increment counter
  void increment() {
    count.value++;
    onValueChanged?.call(count.value);
  }
  
  // Decrement counter
  void decrement() {
    if (count.value > 1) {
      count.value--;
      onValueChanged?.call(count.value);
    }
  }
  
  // Reset counter
  void reset({int value = 1}) {
    count.value = value;
    onValueChanged?.call(count.value);
  }
  
  // Set counter value directly
  void setValue(int value) {
    if (value >= 1) {
      count.value = value;
      onValueChanged?.call(count.value);
    }
  }
  
  // Check if decrement is enabled
  bool get canDecrement => count.value > 1;
  
  // Get current color for minus button
  Color get currentMinusColor => canDecrement ? minusButtonColor : Colors.grey;
}