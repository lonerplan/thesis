import '../../models/detection_result_model.dart';

/// Produces mock detection outputs keyed to recently analyzed receipts.
class MockResults {
  MockResults._();

  static List<DetectionResultModel> get results => [
    DetectionResultModel(
      receiptId: 'receipt-001',
      walletName: 'GCash',
      finalClassification: 'Potentially Forged',
      fakeProbability: 85,
      textClassification: 'Potentially Forged',
      imageClassification: 'Potentially Forged',
      textFakeProbability: 81,
      imageFakeProbability: 88,
      finalTextPrediction: 'Potentially Forged',
      finalImagePrediction: 'Potentially Forged',
      combinedPrediction: 'Potentially Forged',
      issues: [
        'Possible reference number formatting inconsistency.',
        'Unusual transaction text formatting.',
        'Potential image manipulation artifact.',
      ],
      analyzedAt: DateTime.now().subtract(const Duration(days: 4, hours: 2)),
      extractedText: 'Ref: 2024-5555-4444\nAmount: PHP 1,250.00\nSender: Juan Dela Cruz',
      receiptImagePath: 'mock_receipt_1.jpg',
    ),
    DetectionResultModel(
      receiptId: 'receipt-002',
      walletName: 'Maya',
      finalClassification: 'Likely Genuine',
      fakeProbability: 12,
      textClassification: 'Likely Genuine',
      imageClassification: 'Likely Genuine',
      textFakeProbability: 9,
      imageFakeProbability: 15,
      finalTextPrediction: 'Likely Genuine',
      finalImagePrediction: 'Likely Genuine',
      combinedPrediction: 'Likely Genuine',
      issues: [
        'No major irregularities detected in the sample mock transcript.',
      ],
      analyzedAt: DateTime.now().subtract(const Duration(days: 2, hours: 1)),
      extractedText: 'Ref: 7845123\nAmount: PHP 350.00\nMerchant: Trusted Mart',
      receiptImagePath: 'mock_receipt_2.png',
    ),
  ];
}
