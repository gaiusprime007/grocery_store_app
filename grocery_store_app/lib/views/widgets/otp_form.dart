import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/views/controllers/auth/otp_controller.dart';

class CustomOTPForm extends StatelessWidget {
  CustomOTPForm({super.key});

  final controller = Get.find<OtpController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(6, (index) {
          return SizedBox(
            width: 50,
            height: 50,
            child: TextFormField(
              showCursor: false,
              controller: controller.controller[index],
              focusNode: controller.focusNode[index],
              onChanged: (value) => controller.onChanged(value, index),
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              decoration: InputDecoration(
                counterText: '',
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

