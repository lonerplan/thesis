import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Reusable action button styled to match the TrueReceipt fintech aesthetic.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isPrimary = true,
    this.icon,
    this.isLoading = false,
  });

  /// Text displayed within the action button.
  final String label;

  /// Callback triggered when the button is pressed.
  final VoidCallback onPressed;

  /// Visibility state for the primary or secondary style.
  final bool isPrimary;

  /// Optional leading icon displayed before the label.
  final IconData? icon;

  /// Shows a loading indicator if the action is in progress.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isPrimary ? AppColors.primary : AppColors.surface;
    final textColor = isPrimary ? Colors.white : AppColors.mainText;
    final borderColor = isPrimary ? AppColors.primary : AppColors.border;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: borderColor),
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon),
                    const SizedBox(width: 8),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}
