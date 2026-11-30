import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Displays the application overview and product disclaimer for the demo build.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About TrueReceipt'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TrueReceipt',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Verify Before You Trust.',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'TrueReceipt is a mobile application designed to identify potentially manipulated e-wallet payment receipt screenshots through text-based and image-based forensic classification.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.secondaryText,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Supported Platforms',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const _InfoBullet(text: 'GCash'),
              const _InfoBullet(text: 'Maya'),
              const _InfoBullet(text: 'GoTyme'),
              const SizedBox(height: 22),
              Text(
                'Technologies planned',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const _InfoBullet(text: 'Flutter'),
              const _InfoBullet(text: 'Python'),
              const _InfoBullet(text: 'Supabase'),
              const _InfoBullet(text: 'OCR'),
              const _InfoBullet(text: 'TF-IDF'),
              const _InfoBullet(text: 'Random Forest'),
              const _InfoBullet(text: 'Support Vector Machine'),
              const _InfoBullet(text: 'Convolutional Neural Network'),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
                ),
                child: Text(
                  'Disclaimer: This demo application does not confirm actual transactions. It only analyzes the visual and textual characteristics of uploaded screenshots for demonstration purposes.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBullet extends StatelessWidget {
  const _InfoBullet({required this.text});

  /// Short string shown as a supported platform or planned technology bullet.
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(text),
        ],
      ),
    );
  }
}
