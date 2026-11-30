import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Renders a percentage indicator for fake probability and classification strength.
class ProbabilityIndicator extends StatelessWidget {
  const ProbabilityIndicator({
    super.key,
    required this.value,
    required this.label,
    this.isDanger = true,
  });

  /// Percentage value from 0 to 100 for the probability indicator.
  final double value;

  /// Label placed next to the percentage display.
  final String label;

  /// Whether the score should use the danger tone or the success tone.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final barColor = isDanger ? AppColors.danger : AppColors.success;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${value.toInt()}%',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.mainText,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: (value / 100).clamp(0.0, 1.0),
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
