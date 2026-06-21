import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/configs/helper_methods/validators.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/constants/app_typography.dart';
import 'package:grocery_store_app/views/controllers/profile_controller/profile_controller.dart';
import 'package:grocery_store_app/views/widgets/button.dart';
import 'package:grocery_store_app/views/widgets/header.dart';
import 'package:grocery_store_app/views/widgets/profile_photo.dart';
import 'package:grocery_store_app/views/widgets/textfield.dart';

class EditProfileScreen extends StatelessWidget {
  EditProfileScreen({super.key});

  final c = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: HeaderWidget(label: 'Edit Profile', fontSize: 24),
        elevation: 1,
        // backgroundColor: AppColors.primary,
        shadowColor: Colors.black,
        forceMaterialTransparency: true,
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Align(
                alignment: AlignmentGeometry.center,
                child: ProfilePhoto(radius: 50, editable: true),
              ),
            ),

            SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),

              child: Form(
                key: c.editProfileFormKey,
                child: Column(
                  children: [
                    //Full name
                    _buildCaptionSection(
                      Icons.person_outline_rounded,
                      'First name',
                    ),
                    CustomTextField(
                      controller: c.editFName,
                      hintText: 'First name',
                      validator: Validators.firstNameValidator,
                    ),
                    SizedBox(height: 20),
                    // Last name
                    _buildCaptionSection(
                      Icons.person_outline_rounded,
                      'Last name',
                    ),
                    CustomTextField(
                      controller: c.editLName,
                      hintText: 'Last name',
                      validator: Validators.lastNameValidator,
                    ),
                    SizedBox(height: 20),

                    // email
                    _buildCaptionSection(Icons.mail_outline_outlined, 'Email'),
                    CustomTextField(
                      controller: c.editEmail,
                      hintText: 'Email',
                      validator: Validators.emailValidator,
                    ),
                    SizedBox(height: 20),

                    // phone number
                    _buildCaptionSection(Icons.phone, 'Phone number'),
                    CustomTextField(
                      controller: c.editPhone,
                      hintText: 'Phone number',
                      validator: Validators.phoneValidator,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      keyboardType: TextInputType.phone,
                    ),

                    SizedBox(height: 20),

                    // email
                    _buildCaptionSection(
                      Icons.location_on_outlined,
                      'Delivery Address',
                    ),
                    CustomTextField(
                      controller: c.editEmail,

                      hintText: 'Address',
                      validator: Validators.emailValidator,
                    ),

                    // CustomTextField(formKey: formKey, controller: controller)
                  ],
                ),
              ),
            ),

            SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                CustomButton(
                  adjustabeWidth: true,
                  width: MediaQuery.of(context).size.width * 0.35,
                  onPressed: () {},
                  child: Text(
                    'Save',
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: AppColors.surface,
                    ),
                  ),
                ),
                CustomButton(
                  adjustabeWidth: true,
                  width: MediaQuery.of(context).size.width * 0.35,
                  onPressed: () {},
                  isSecondary: true,
                  child: Text(
                    'Cancel',
                    style: AppTypography.textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //
  Widget _buildCaptionSection(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          SizedBox(width: 5),
          Text(
            title,
            style: AppTypography.textTheme.bodySmall?.copyWith(
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
