import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/views/controllers/auth/auth_controller.dart';
import 'package:grocery_store_app/views/widgets/button.dart';
import 'package:grocery_store_app/views/widgets/header.dart';
import 'package:grocery_store_app/views/widgets/otp_form.dart';
import 'package:grocery_store_app/views/widgets/progress_indicator.dart';
import 'package:grocery_store_app/views/widgets/text_links.dart';

class VerifyOtpScreen extends StatelessWidget {
  VerifyOtpScreen({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments ?? {};

    final phone =
        args['phone'] ??
        '+233 20 721 1036'; // Default phone number if not provided
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Header
              HeaderWidget(
                label: 'Verify Phone Number',
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
              SizedBox(height: 20),

              Text('Enter the 6-digit code sent to '),
              Text(phone),
              SizedBox(height: 50),

              CustomOTPForm(),
              SizedBox(height: 50),

              HyperlinkWidget(label: 'Resend Code', onTapped: () {}),
              SizedBox(height: 30),

              CustomButton(
                onPressed: () {
                  Get.offAllNamed(RouteNames.mainshell);
                },
                // onPressed: controller.isLoading.value
                //     ? null
                //     : () async {
                //         final result = await controller.authenticate(
                //           controller.registerFormKey
                //         );
                //         if (result != null) {
                //           Get.offAllNamed(RouteNames.mainshell);
                //         } else {
                //           Get.snackbar(
                //             'Error',
                //             'Failed to verify OTP. Please try again.',
                //           );
                //         }
                //         return;
                //       },
                child: controller.isLoading.value
                    ? CustomProgressIndicator()
                    : Text(
                        'Verify & Continue',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
