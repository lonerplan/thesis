import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Reusable text field widget with validation and consistent styling.
class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
  });

  /// Label shown above the form field.
  final String label;

  /// Optional helper text displayed within the field.
  final String? hintText;

  /// Controller for the current form value.
  final TextEditingController? controller;

  /// Keyboard type for the field input.
  final TextInputType? keyboardType;

  /// Whether the field input should be hidden from view.
  final bool obscureText;

  /// Validation callback invoked when the form is submitted.
  final String? Function(String?)? validator;

  /// Leading icon inside the field.
  final IconData? prefixIcon;

  /// Trailing icon inside the field, useful for toggling password visibility.
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.mainText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}
