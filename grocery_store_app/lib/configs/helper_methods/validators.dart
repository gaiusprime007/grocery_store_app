import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Validators {

   static String? phoneValidator(String? value) {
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
  static String? firstNameValidator(String? value) {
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
  static String? lastNameValidator(String? value) {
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
  static String? emailValidator(String? value) {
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
  static Future<bool> validateForm(GlobalKey<FormState> formKey) async {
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
  
}