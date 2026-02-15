import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/repo/auth_repo.dart';
import 'package:grocery_store_app/services/auth_services.dart';
import 'package:grocery_store_app/services/storage_services.dart';
import 'package:grocery_store_app/services/token_manager.dart';

class AuthController extends GetxController {
  final AuthRepo repo = AuthRepo(services: AuthServices(baseUrl: 'baseUrl'));

  /// Loading indicator for button or API call
  final RxBool isLoading = false.obs;

  // Login
  final TextEditingController loginPhoneController = TextEditingController();
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  // Register
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  /// Phone number validator
  /// Checks if the input is not empty and contains exactly 10 digits.
  String? phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number required';
    }

    // Remove spaces and dashes
    final cleanValue = value.replaceAll(RegExp(r'[\s-]'), '');

    // Regex for exactly 10 digits
    final phoneRegex = RegExp(r'^\d{10}$');

    if (!phoneRegex.hasMatch(cleanValue)) {
      return 'Invalid phone number. Must be 10 digits';
    }

    return null; // Valid phone number
  }

  // Name
  /// ================= FIRST NAME =================
  String? firstNameValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'First name is required';
    }

    final nameRegex = RegExp(r"^[a-zA-Z]+$");

    if (!nameRegex.hasMatch(value.trim())) {
      return 'Enter a valid first name';
    }

    return null;
  }

  /// ================= LAST NAME =================
  String? lastNameValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Last name is required';
    }

    final nameRegex = RegExp(r"^[a-zA-Z]+$");

    if (!nameRegex.hasMatch(value.trim())) {
      return 'Enter a valid last name';
    }

    return null;
  }

  /// ================= EMAIL =================
  String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email';
    }

    return null;
  }

  /// ================= FORM VALIDATION =================
  Future<bool> validateForm(GlobalKey<FormState> formKey) async {
    final formState = formKey.currentState;

    if (formState == null) {
      debugPrint('Form not mounted');
      return false;
    }

    if (!formState.validate()) {
      FocusScope.of(Get.context!).unfocus();
      return false;
    }

    return true;
  }

  Future<void> simulateDelay() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 2));
    isLoading.value = false;
  }

  Future<void> authenticate(GlobalKey<FormState> formKey, String phone) async {
    // Validate form
    if (!await validateForm(formKey)) return null;

    isLoading.value = true;
    try {
      // await Future.delayed(const Duration(seconds: 2));
      final exists = await repo.checkUserStatus(phone);

      await repo.sendOTP(phone);

      if (exists) {}

      // Navigate to OTP verification page after successful validation
      // Get.toNamed(RouteNames.verifyOtp);
    } catch (e) {
      print('Authentication error: $e');
      Get.snackbar('Error', 'Failed to authenticate. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    isLoading.value = true;

    try {
      // instance of the repo ina varialble
      final auth = await repo.verifyOTP(phone: phone, otp: otp);

      // IF auth is cuccessfull, save tokent
      if (auth != null && auth.user != null) {
        await TokenManager.saveTokens(
          accessToken: auth.accessToken ?? '',
          refreshToken: auth.refreshToken ?? '',
        );

        await StorageManager.saveUser(auth.user!);
      }
    } catch (e) {
      print('Unable to verify $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    loginPhoneController.clear();
    super.onClose();
  }

  @override
  void dispose() {
    loginPhoneController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
