import 'package:flutter/material.dart';
import '../../core/theme/theme_x.dart';
import 'package:grocery_store_app/constants/app_colors.dart';

// Theme-aware button
class CustomButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  final double? width;
  final double? height;
  final bool? adjustabeWidth;
  final bool isSecondary;

  const CustomButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
    this.adjustabeWidth = false,
    this.width,
    this.height,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: SizedBox(
        width: adjustabeWidth! ? width : double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            foregroundColor: AppColors.primary,
            backgroundColor: isSecondary
                ? context.surface
                : AppColors.primary,
            disabledBackgroundColor: theme.colorScheme.onSurface.withValues(alpha: 
              0.12,
            ),
            elevation: 0,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: isSecondary ? AppColors.primary : context.surface,
              ),

              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : DefaultTextStyle.merge(
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                  child: child,
                ),
        ),
      ),
    );
  }
}
