import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/receipt_model.dart';

/// Displays a compact receipt item for the history and activity lists.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.receipt, this.onTap});

  /// Receipt model shown in the list item.
  final ReceiptModel receipt;

  /// Optional tap callback for navigating to receipt details.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (receipt.classification) {
      'Potentially Forged' || 'Failed' => AppColors.danger,
      'Likely Genuine' => AppColors.success,
      'Pending' => AppColors.warning,
      _ => AppColors.secondaryText,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.receipt_long, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receipt.walletName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${receipt.analysisDate.day}/${receipt.analysisDate.month}/${receipt.analysisDate.year}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    receipt.classification,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (receipt.status == 'Analyzed') ...[
                  const SizedBox(height: 6),
                  Text(
                    '${receipt.fakeProbability.toInt()}%',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.mainText,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
