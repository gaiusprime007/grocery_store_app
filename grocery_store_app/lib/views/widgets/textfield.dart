import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  // Properties
  final String? hintText;
  final String? label;
  final int? maxLength;
  final String? errorText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  // Decoration
  final bool? isFilled;
  final Color? fillColor;
  final bool? isPassword;
  final Color? borderColor;
  final Color? textColor;
  final Color? labelColor;
  final Color? prefixIconColor;
  final Color? suffixIconColor;

  // Operations
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  // final GlobalKey<FormState>? formKey;

  const CustomTextField({
    super.key,
    this.hintText,
    this.label,
    this.maxLength,
    this.labelColor,
    this.inputFormatters,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.fillColor,
    this.borderColor,
    this.isFilled,
    this.textColor,
    this.keyboardType,
    // this.formKey,
    required this.controller,
    this.isPassword,
    this.validator,
    this.prefixIconColor,
    this.suffixIconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.transparent,
      ),
      width: double.infinity,
      child: TextFormField(
        inputFormatters: inputFormatters,
        keyboardType: keyboardType,
        maxLength: maxLength ,
        validator: validator,
        controller: controller,
        obscureText: isPassword ?? false,
        showCursor: true,
        cursorErrorColor: Colors.green,
        style: TextStyle(color: textColor),
        decoration: InputDecoration(

          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.red, width: 1.5),
          ),
          // Error border
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.green, width: 1.5),
          ),

          // Regular borders
          floatingLabelStyle: TextStyle(color: Colors.grey),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey, width: 1.5),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.green, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),

          // Fill color and label
          filled: isFilled ?? false,
          fillColor: fillColor ?? Colors.transparent,
          labelText: label,
          labelStyle: TextStyle(color: labelColor),
          hintText: hintText,

          // Icons
          prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
          prefixIconColor: prefixIconColor,
          suffixIcon: suffixIcon != null ? Icon(suffixIcon) : null,
          suffixIconColor: suffixIconColor,
        ),
      ),
    );
  }
}
