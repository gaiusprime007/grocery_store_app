import 'package:flutter/material.dart';

class HeaderWidget extends StatelessWidget {
  final String label;
  final double? fontSize;
  final Color? fontColor;
  final FontWeight? fontWeight;
  const HeaderWidget({
    super.key,
    required this.label,
    this.fontSize,
    this.fontColor,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: fontColor, 
        fontSize: fontSize,
        fontWeight: fontWeight),
    );
  }
}
