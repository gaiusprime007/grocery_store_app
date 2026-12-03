import 'package:flutter/material.dart';
import '../theme/theme_x.dart';

import '../../constants/app_colors.dart';

/// GroceryStore brand mark — a leaf inside a soft mint circle (matches the
/// Figma auth screens).
class LeafLogo extends StatelessWidget {
  const LeafLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: context.mint, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(
        Icons.eco_rounded,
        size: size * 0.5,
        color: AppColors.primaryDark,
      ),
    );
  }
}
