import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../services/detection_service.dart';
import '../../services/receipt_service.dart';

/// Simulates the sequential analysis process before the detection result is shown.
class AnalysisLoadingScreen extends StatefulWidget {
  const AnalysisLoadingScreen({super.key});

  @override
  State<AnalysisLoadingScreen> createState() => _AnalysisLoadingScreenState();
}

class _AnalysisLoadingScreenState extends State<AnalysisLoadingScreen> {
  final DetectionService _detectionService = DetectionService();
  final List<String> _steps = [
    'Preparing receipt image',
    'Extracting receipt text',
    'Analyzing text characteristics',
    'Examining image characteristics',
    'Combining classification results',
  ];
  int _currentStep = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startAnalysisFlow();
  }

  /// Runs the analysis steps, stores the receipt, then shows its result.
  Future<void> _startAnalysisFlow() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final walletName = args['walletName'] as String? ?? 'GCash';
    final imagePath = args['imagePath'] as String? ?? '';
    final imageName = args['imageName'] as String? ?? 'receipt.jpg';

    try {
      if (imagePath.isEmpty) {
        throw StateError('The selected receipt image is missing.');
      }

      await _detectionService.preprocessReceiptImage();
      if (!mounted) return;
      setState(() => _currentStep = 1);
      await _detectionService.extractReceiptText();
      if (!mounted) return;
      setState(() => _currentStep = 2);
      await _detectionService.classifyReceiptText();
      if (!mounted) return;
      setState(() => _currentStep = 3);
      await _detectionService.classifyReceiptImage();
      if (!mounted) return;
      setState(() => _currentStep = 4);
      final result = await _detectionService.combinePredictions(
        walletName: walletName,
      );
      final imageBytes = await File(imagePath).readAsBytes();
      final savedReceipt = await ReceiptService().addAnalyzedReceipt(
        walletName: walletName,
        fileName: imageName,
        imageBytes: imageBytes,
        result: result,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacementNamed(
        AppRoutes.detectionResult,
        arguments: {
          'walletName': walletName,
          'imagePath': imagePath,
          'imageName': imageName,
          'fakeProbability': result.fakeProbability,
          'receiptId': savedReceipt.id,
        },
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _errorMessage = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_errorMessage == null)
                  const SizedBox(
                    width: 80,
                    height: 80,
                    child: CircularProgressIndicator(strokeWidth: 6),
                  )
                else
                  const Icon(
                    Icons.error_outline,
                    size: 72,
                    color: AppColors.danger,
                  ),
                const SizedBox(height: 28),
                Text(
                  _errorMessage == null
                      ? 'Analyzing Receipt'
                      : 'Receipt could not be saved',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ??
                      'Please wait while TrueReceipt examines your uploaded screenshot.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _errorMessage == null
                        ? AppColors.secondaryText
                        : AppColors.danger,
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.uploadReceipt,
                      (route) => false,
                    ),
                    child: const Text('Back to upload'),
                  ),
                ],
                const SizedBox(height: 28),
                ..._steps.asMap().entries.map((entry) {
                  final index = entry.key;
                  final step = entry.value;
                  final isActive = index <= _currentStep;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary.withValues(alpha: 0.08) : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isActive ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isActive ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: isActive ? AppColors.primary : AppColors.secondaryText,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            step,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: isActive ? AppColors.mainText : AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
