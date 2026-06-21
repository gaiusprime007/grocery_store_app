import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/views/controllers/auth/auth_controller.dart';
import 'package:grocery_store_app/views/widgets/button.dart';
import 'package:grocery_store_app/views/widgets/header.dart';
import 'package:grocery_store_app/views/widgets/logo.dart';
import 'package:grocery_store_app/views/widgets/progress_indicator.dart';
import 'package:grocery_store_app/views/widgets/text_links.dart';
import 'package:grocery_store_app/views/widgets/textfield.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    final phoneNUmber = TextEditingController();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 50),
              // Logo
              Logo(imageUrl: 'assets/images/logo_main.png', radius: 70),
              SizedBox(height: 10),
              // Text('The Grocery Store'),
              HeaderWidget(label: 'The Grocery Store', fontSize: 18),
              SizedBox(height: 5),
              Text('Fresh farm products delivered at your door'),
              SizedBox(height: 50),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text('Phone number'),
                      // SizedBox(height: 10),
                      Form(
                        key: controller.loginFormKey,
                        child: Column(
                          children: [
                            CustomTextField(
                              label: 'Phone number',
                              validator: controller.phoneValidator,
                              controller: controller.loginPhoneController,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              keyboardType: TextInputType.phone,
                            ),

                            // TextFormField(
                            //   controller: phoneNUmber,
                            //   validator: (value) {
                            //     if (value == null || value.isEmpty) {
                            //       return 'This shsould not be empty';
                            //     }
                            //     return null;
                            //   },
                            //   decoration: InputDecoration(
                            //     label: Icon(Icons.person),
                            //     hintText: 'Type here',
                            //     hintStyle: TextStyle(color: Colors.red),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // SizedBox(height: 20),

              // Row(
              //   mainAxisAlignment: MainAxisAlignment.end,
              //   children: [
              //     HyperlinkWidget(label: 'Forgot Password', onTapped: () {}),
              //   ],
              // ),
              SizedBox(height: 20),

              Obx(
                () => CustomButton(
                  onPressed: () async {
                    final isValid = await controller.validateForm(
                      controller.loginFormKey,
                    );
                    // Check if form is valid
                    if (!isValid) return;
                    // if (!controller.loginFormKey.currentState!.validate()) {
                    //   return null;
                    // }

                    // show loader for 3 seconds
                    await controller.simulateDelay();

                    // Navigate to OTP screen
                    Get.toNamed(
                      RouteNames.verifyOtp,
                      arguments: {
                        'phone': controller.loginPhoneController.text.trim(),
                      },
                    );
                  },
                  child: controller.isLoading.value
                      ? CustomProgressIndicator()
                      : Text(
                          'Authenticate',
                          style: TextStyle(color: AppColors.background),
                        ),
                ),
              ),
              SizedBox(height: 25),
              HyperlinkWidget(
                caption: 'New here?',
                label: 'Create an account',
                onTapped: () => Get.toNamed(RouteNames.register),
                icon: Icons.person,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
