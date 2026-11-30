import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/result_card.dart';

/// Displays the final mock analysis result and supporting forensic summary.
class DetectionResultScreen extends StatelessWidget {
  const DetectionResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final walletName = args['walletName'] as String? ?? 'GCash';
    final imagePath = args['imagePath'] as String? ?? '';
    final fakeProbability = (args['fakeProbability'] as num?)?.toDouble() ?? 85.0;
    final isFake = fakeProbability >= 50;
    final statusColor = isFake ? AppColors.danger : AppColors.success;
    final statusText = isFake ? 'Potentially Forged' : 'Likely Genuine';
    final statusLabel = isFake ? 'Potentially Forged' : 'Likely Genuine';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Result'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        walletName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Date analyzed: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: imagePath.isEmpty
                    ? Container(
                        height: 180,
                        width: double.infinity,
                        color: AppColors.primary.withValues(alpha: 0.06),
                        alignment: Alignment.center,
                        child: const Icon(Icons.image_not_supported_outlined, size: 42, color: AppColors.primary),
                      )
                    : Image.file(
                        File(imagePath),
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      statusText,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${fakeProbability.toInt()}%',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.mainText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Estimated probability of forgery',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        minHeight: 12,
                        value: (fakeProbability / 100).clamp(0.0, 1.0),
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ResultCard(
                title: 'Text Analysis',
                classification: 'Potentially Forged',
                fakeProbability: 81,
                previewText: 'Ref: 2024-5555-4444\nPossible reference number formatting inconsistency.',
                issues: [
                  'Possible reference number formatting inconsistency.',
                  'Unusual transaction text formatting.',
                  'Missing expected receipt information.',
                ],
              ),
              ResultCard(
                title: 'Image Analysis',
                classification: 'Potentially Forged',
                fakeProbability: 88,
                previewText: 'Image-based forensic observations indicate possible manipulation artifacts.',
                issues: [
                  'Possible font inconsistency.',
                  'Unusual text alignment.',
                  'Potential image manipulation artifact.',
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Final Classification',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ClassificationRow(label: 'Text prediction', value: 'Potentially Forged'),
                    _ClassificationRow(label: 'Image prediction', value: 'Potentially Forged'),
                    _ClassificationRow(label: 'Combined prediction', value: 'Potentially Forged'),
                    _ClassificationRow(label: 'Final fake probability', value: '${fakeProbability.toInt()}%'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
                ),
                child: Text(
                  'TrueReceipt analyzes the visual and textual characteristics of uploaded screenshots. It does not directly verify transactions through GCash, Maya, or GoTyme. Always confirm payments through the official e-wallet application.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.mainText,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: 'Analyze Another Receipt',
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.uploadReceipt,
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'View Receipt History',
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.receiptHistory),
                isPrimary: false,
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Back to Dashboard',
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.dashboard,
                  (route) => false,
                ),
                isPrimary: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassificationRow extends StatelessWidget {
  const _ClassificationRow({required this.label, required this.value});

  /// Descriptive label for the final classification detail.
  final String label;

  /// Value displayed beside the classification label.
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
