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

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: HeaderWidget(
          label: 'Register',
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        centerTitle: true,
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 20),
                Logo(imageUrl: 'assets/images/logo_main.png', radius: 50),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: Form(
                    key: controller.registerFormKey,
                    child: Column(
                      children: [
                        //Full name
                        CustomTextField(
                          controller: controller.firstNameController,
                          label: 'First name',
                          validator: controller.firstNameValidator,
                        ),
                        SizedBox(height: 20),
                        // Last name
                        CustomTextField(
                          controller: controller.lastNameController,
                          label: 'Last name',
                          validator: controller.lastNameValidator,
                        ),
                        SizedBox(height: 20),
                        // email
                        CustomTextField(
                          controller: controller.emailController,
                          label: 'Email',
                          validator: controller.emailValidator,
                        ),
                        SizedBox(height: 20),
                        // phone number
                        CustomTextField(
                          controller: controller.phoneController,
                          label: 'Phone number',
                          validator: controller.phoneValidator,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          keyboardType: TextInputType.phone,
                        ),

                        // CustomTextField(formKey: formKey, controller: controller)
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 30),

                Obx(
                  () => CustomButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () async {
                            // await controller.validatePhoneAndSubmit(formKey);
                            Get.toNamed(
                              RouteNames.verifyOtp,
                              arguments: {
                                'phone': controller.phoneController.text.trim(),
                              },
                            );
                          },
                    child: controller.isLoading.value
                        ? CustomProgressIndicator()
                        : Text(
                            'Register',
                            style: TextStyle(color: AppColors.background),
                          ),
                  ),
                ),

                SizedBox(height: 25),
                HyperlinkWidget(
                  caption: 'Already have an account?',
                  label: 'Login',
                  onTapped: () => Get.toNamed(RouteNames.login),
                  icon: Icons.person,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
