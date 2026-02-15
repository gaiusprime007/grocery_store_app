import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OtpController extends GetxController {
  final RxList<FocusNode> focusNode = List.generate(
    6,
    (index) => FocusNode(),
  ).obs;

  final RxList<TextEditingController> controller = List.generate(
    6,
    (index) => TextEditingController(),
  ).obs;

  //changed
  void onChanged(String value, int index) {
    if (value.length == 1 && index < focusNode.length - 1) {
      focusNode[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      focusNode[index - 1].requestFocus();
    }

    //check if all fields are filled
    if (index == 5 && value.isNotEmpty) {
      String otp = controller.map((c) => c.text).join();
      if (otp.length == 6) {
        verifyOtp(otp);
      }
    }
  }

  void verifyOtp(String otp) {
    print('Verifying OTP: $otp');
    // Add your verification logic here
  }

  void resendOTP() {
    // Clear all fields
    for (var c in controller) {
      c.clear();
    }
    // Reset focus to first field
    focusNode[0].requestFocus();

    // Call your resend API
    print('Resending OTP...');
  }

  @override
  void dispose() {
    for (var c in controller) {
      c.dispose();
    }
    for (var focusNode in focusNode) {
      focusNode.dispose();
    }
    super.dispose();
  }
}
