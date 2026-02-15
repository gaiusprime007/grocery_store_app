// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';
// // import '../controllers/widgets/counter_controller.dart';

// // class CounterWidget extends StatelessWidget {
// //   final int initialValue;
// //   final Function(int)? onValueChanged;
// //   final double buttonSize;
// //   final Color minusButtonColor;
// //   final Color plusButtonColor;
// //   final Color iconColor;
// //   final bool createNewController;
// //   final String? tag;

// //   CounterWidget({
// //     super.key,
// //     this.initialValue = 1,
// //     this.onValueChanged,
// //     this.buttonSize = 36,
// //     this.minusButtonColor = Colors.red,
// //     this.plusButtonColor = Colors.green,
// //     this.iconColor = Colors.white,
// //     this.createNewController = false,
// //     this.tag,
// //   });

// //   // Helper method to get controller instance
// //   CounterController get controller {
// //     if (createNewController) {
// //       // Create a new controller with unique tag
// //       final tagValue = tag ?? 'counter_${UniqueKey().toString()}';
// //       return Get.put(CounterController(), tag: tagValue);
// //     } else {
// //       // Use existing controller or create default one
// //       return Get.put(CounterController());
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     // Initialize controller with widget parameters
// //     controller.initialize(
// //       initialValue: initialValue,
// //       buttonSizeValue: buttonSize,
// //       minusColor: minusButtonColor,
// //       plusColor: plusButtonColor,
// //       iconColorValue: iconColor,
// //       valueChangedCallback: onValueChanged,
// //     );

// //     return Container(
// //       width: 150,
// //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           // Minus button (round)
// //           Obx(
// //             () => Container(
// //               width: controller.buttonSize.value,
// //               height: controller.buttonSize.value,
// //               decoration: BoxDecoration(
// //                 color: controller.currentMinusColor,
// //                 shape: BoxShape.circle,
// //               ),
// //               child: IconButton(
// //                 onPressed: controller.canDecrement
// //                     ? controller.decrement
// //                     : null,
// //                 icon: Icon(
// //                   Icons.remove,
// //                   size: 20,
// //                   color: controller.iconColor.value,
// //                 ),
// //                 padding: EdgeInsets.zero,
// //               ),
// //             ),
// //           ),

// //           // Counter display
// //           Obx(
// //             () => Text(
// //               '${controller.count.value}',
// //               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
// //             ),
// //           ),

// //           // Plus button (round)
// //           Obx(
// //             () => Container(
// //               width: controller.buttonSize.value,
// //               height: controller.buttonSize.value,
// //               decoration: BoxDecoration(
// //                 color: controller.plusButtonColor.value,
// //                 shape: BoxShape.circle,
// //               ),
// //               child: IconButton(
// //                 onPressed: controller.increment,
// //                 icon: Icon(
// //                   Icons.add,
// //                   size: 20,
// //                   color: controller.iconColor.value,
// //                 ),
// //                 padding: EdgeInsets.zero,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controllers/widgets/counter_controller.dart';

// class CounterWidget extends StatelessWidget {
//   final int initialValue;
//   final Function(int)? onValueChanged;
//   final double buttonSize;
//   final Color minusButtonColor;
//   final Color plusButtonColor;
//   final Color iconColor;
//   final bool createNewController;
//   final String? tag;

//   CounterWidget({
//     super.key,
//     this.initialValue = 1,
//     this.onValueChanged,
//     this.buttonSize = 36,
//     this.minusButtonColor = Colors.red,
//     this.plusButtonColor = Colors.green,
//     this.iconColor = Colors.white,
//     this.createNewController = false,
//     this.tag,
//   });

//   // Helper method to get controller instance
//   CounterController get controller {
//     if (createNewController) {
//       // Create a new controller with unique tag
//       final tagValue = tag ?? 'counter_${UniqueKey().toString()}';
//       return Get.put(CounterController(), tag: tagValue);
//     } else {
//       // Use existing controller or create default one
//       return Get.put(CounterController());
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Initialize controller with widget parameters
//     controller.initialize(
//       initialValue: initialValue,
//       buttonSizeValue: buttonSize,
//       minusColor: minusButtonColor,
//       plusColor: plusButtonColor,
//       iconColorValue: iconColor,
//       valueChangedCallback: onValueChanged,
//     );

//     return Container(
//       width: 150,
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           // Minus button (round)
//           Obx(
//             () => Material(
//               color: Colors.transparent,
//               child: Container(
//                 width: controller.buttonSize.value,
//                 height: controller.buttonSize.value,
//                 decoration: BoxDecoration(
//                   color: controller.currentMinusColor,
//                   shape: BoxShape.circle,
//                 ),
//                 child: IconButton(
//                   onPressed: controller.canDecrement
//                       ? controller.decrement
//                       : null,
//                   icon: Icon(
//                     Icons.remove,
//                     size: 20,
//                     color: controller.iconColor,
//                   ),
//                   padding: EdgeInsets.zero,
//                 ),
//               ),
//             ),
//           ),

//           // Counter display
//           Obx(
//             () => Text(
//               '${controller.count.value}',
//               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//           ),

//           // Plus button (round)
//           Obx(
//             () => Material(
//               color: Colors.transparent,
//               child: Container(
//                 width: controller.buttonSize.value,
//                 height: controller.buttonSize.value,
//                 decoration: BoxDecoration(
//                   color: controller.plusButtonColor,
//                   shape: BoxShape.circle,
//                 ),
//                 child: IconButton(
//                   onPressed: controller.increment,
//                   icon: Icon(Icons.add, size: 20, color: controller.iconColor),
//                   padding: EdgeInsets.zero,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/widgets/counter_controller.dart';

class CounterWidget extends StatelessWidget {
  final int initialValue;
  final Function(int)? onValueChanged;
  final double buttonSize;
  final Color minusButtonColor;
  final Color plusButtonColor;
  final Color iconColor;
  final bool createNewController;
  final String? tag;

  const CounterWidget({
    super.key,
    this.initialValue = 1,
    this.onValueChanged,
    this.buttonSize = 36,
    this.minusButtonColor = Colors.red,
    this.plusButtonColor = Colors.green,
    this.iconColor = Colors.white,
    this.createNewController = false,
    this.tag,
  });

  @override
  Widget build(BuildContext context) {
    // Get or create controller
    final CounterController controller;
    if (createNewController) {
      final tagValue = tag ?? 'counter_${UniqueKey().toString()}';
      controller = Get.put(CounterController(), tag: tagValue);
    } else {
      controller = Get.find<CounterController>();
    }
    
    // Initialize controller
    controller.initialize(
      initialValue: initialValue,
      buttonSizeValue: buttonSize,
      minusColor: minusButtonColor,
      plusColor: plusButtonColor,
      iconColorValue: iconColor,
      valueChangedCallback: onValueChanged,
    );

    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Obx(() {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Minus button (round)
            Container(
              width: controller.buttonSize.value,
              height: controller.buttonSize.value,
              decoration: BoxDecoration(
                color: controller.currentMinusColor,
                shape: BoxShape.circle,
              ),
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  onPressed: controller.canDecrement ? controller.decrement : null,
                  icon: Icon(
                    Icons.remove,
                    size: 20,
                    color: controller.iconColor,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),

            // Counter display
            Text(
              '${controller.count.value}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Plus button (round)
            Container(
              width: controller.buttonSize.value,
              height: controller.buttonSize.value,
              decoration: BoxDecoration(
                color: controller.plusButtonColor,
                shape: BoxShape.circle,
              ),
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  onPressed: controller.increment,
                  icon: Icon(
                    Icons.add,
                    size: 20,
                    color: controller.iconColor,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}