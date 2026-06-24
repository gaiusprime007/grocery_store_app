import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_colors.dart';
import '../utils/phone.dart';

/// Reusable Ghana phone input: fixed `+233` prefix, a 9-digit hint, and live
/// normalisation (drops a typed/pasted leading `0` or `233`). The [controller]
/// holds the 9-digit local part; use `Phone.toE164(controller.text)` to submit.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.label = 'Phone number',
    this.validator = Phone.validate,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      validator: validator,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        GhanaPhoneInputFormatter(),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: '24 123 4567',
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            '${Phone.dialCode}  ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}
