import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/receipt_model.dart';
import '../../services/receipt_service.dart';

/// Displays detailed information for a single previously analyzed receipt.
class ReceiptDetailsScreen extends StatelessWidget {
  const ReceiptDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final receiptId = args['receiptId'] as String?;
    final receiptService = ReceiptService();
    final receiptFuture = receiptId == null
        ? Future<ReceiptModel?>.value()
        : receiptService.getReceiptDetail(receiptId);

    return Scaffold(
      appBar: AppBar(title: const Text('Receipt Details')),
      body: FutureBuilder<ReceiptModel?>(
        future: receiptFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: const Text(
                'Database access unavailable.\n'
                'Run supabase/permissions_fix.sql in Supabase.',
                textAlign: TextAlign.center,
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final receipt = snapshot.data;
          if (receipt == null) {
            return const Center(child: Text('Receipt not found.'));
          }

          final statusColor = switch (receipt.classification) {
            'Potentially Forged' || 'Failed' => AppColors.danger,
            'Likely Genuine' => AppColors.success,
            'Pending' => AppColors.warning,
            _ => AppColors.secondaryText,
          };

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: FutureBuilder<String>(
                      future: receiptService.createImageUrl(receipt.imagePath),
                      builder: (context, imageSnapshot) {
                        if (imageSnapshot.hasError) {
                          return Container(
                            height: 220,
                            width: double.infinity,
                            alignment: Alignment.center,
                            color: AppColors.primary.withValues(alpha: 0.08),
                            child: Text(
                              'Unable to load receipt image: '
                              '${imageSnapshot.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.danger,
                              ),
                            ),
                          );
                        }
                        if (!imageSnapshot.hasData) {
                          return const SizedBox(
                            height: 220,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return Image.network(
                          imageSnapshot.data!,
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                height: 220,
                                alignment: Alignment.center,
                                color: AppColors.primary.withValues(
                                  alpha: 0.08,
                                ),
                                child: Text(
                                  'Unable to display receipt image: $error',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        receipt.walletName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          receipt.classification,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _DetailRow(
                    label: 'Upload date',
                    value:
                        '${receipt.uploadedAt.day}/${receipt.uploadedAt.month}/${receipt.uploadedAt.year}',
                  ),
                  _DetailRow(
                    label: 'Analysis date',
                    value:
                        '${receipt.analysisDate.day}/${receipt.analysisDate.month}/${receipt.analysisDate.year}',
                  ),
                  _DetailRow(
                    label: 'Text classification',
                    value: receipt.textClassification,
                  ),
                  _DetailRow(
                    label: 'Image classification',
                    value: receipt.imageClassification,
                  ),
                  _DetailRow(
                    label: 'Final classification',
                    value: receipt.classification,
                  ),
                  _DetailRow(label: 'Status', value: receipt.status),
                  if (receipt.status == 'Analyzed')
                    _DetailRow(
                      label: 'Fake probability',
                      value: '${receipt.fakeProbability.toInt()}%',
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Detected irregularities',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...receipt.detectedIssues.map(
                    (issue) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.warning,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              issue,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  /// Label heading for the detail metadata row.
  final String label;

  /// Value text shown alongside the label.
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
