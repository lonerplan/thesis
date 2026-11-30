import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_button.dart';

/// Shows a confirmation step before the user begins the mock analysis process.
class ReceiptPreviewScreen extends StatelessWidget {
  const ReceiptPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final walletName = args['walletName'] as String? ?? 'GCash';
    final imagePath = args['imagePath'] as String? ?? '';
    final imageName = args['imageName'] as String? ?? 'receipt.jpg';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Preview'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: imagePath.isEmpty
                    ? Container(
                        height: 260,
                        width: double.infinity,
                        color: AppColors.primary.withValues(alpha: 0.08),
                        child: const Icon(Icons.image_not_supported_outlined, size: 54, color: AppColors.primary),
                      )
                    : Image.file(
                        File(imagePath),
                        height: 260,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(
                            walletName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'File: $imageName',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Make sure the uploaded image is a clear screenshot of the payment receipt.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: 'Confirm and Analyze',
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.analysisLoading,
                    arguments: {
                      'walletName': walletName,
                      'imagePath': imagePath,
                      'imageName': imageName,
                    },
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Change Image',
                onPressed: () => Navigator.of(context).pop(),
                isPrimary: false,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
