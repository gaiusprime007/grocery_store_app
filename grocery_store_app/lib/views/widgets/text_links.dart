import 'package:flutter/material.dart';
import '../../core/theme/theme_x.dart';

import 'package:grocery_store_app/constants/app_colors.dart';

class HyperlinkWidget extends StatelessWidget {
  final String? caption;
  final IconData? icon;
  final String label;

  final VoidCallback onTapped;
  const HyperlinkWidget({
    super.key,
    this.caption,
    this.icon,
    required this.label,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          caption ?? '',
          style: TextStyle(
            color: context.textSecondary,
            fontWeight: FontWeight.w400,
            fontSize: 16,
          ),
        ),
        SizedBox(width: 3),
        InkWell(
          onTap: onTapped,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w400,
              fontSize: 16,
            ),
          ),
        ),

        Icon(icon, color: AppColors.primary),
      ],
    );
  }
}
