import 'package:flutter_test/flutter_test.dart';
import 'package:true_receipt/models/receipt_model.dart';

void main() {
  test('maps an analyzed Supabase receipt and its detection result', () {
    final receipt = ReceiptModel.fromSupabaseRow({
      'id': 'receipt-id',
      'wallet_type': 'Maya',
      'image_path': 'user-id/receipt.png',
      'status': 'Analyzed',
      'uploaded_at': '2026-11-26T10:00:00.000Z',
      'detection_results': [
        {
          'text_result': 'Potentially Forged',
          'image_result': 'Potentially Forged',
          'fake_probability': 85.5,
          'final_result': 'Fake',
          'analyzed_at': '2026-11-26T10:05:00.000Z',
        },
      ],
    });

    expect(receipt.id, 'receipt-id');
    expect(receipt.walletName, 'Maya');
    expect(receipt.imagePath, 'user-id/receipt.png');
    expect(receipt.status, 'Analyzed');
    expect(receipt.classification, 'Potentially Forged');
    expect(receipt.fakeProbability, 85.5);
  });

  test('maps a receipt without a result as pending', () {
    final receipt = ReceiptModel.fromSupabaseRow({
      'id': 'pending-id',
      'wallet_type': 'GCash',
      'image_path': 'user-id/pending.jpg',
      'status': 'Pending',
      'uploaded_at': '2026-11-26T10:00:00.000Z',
      'detection_results': [],
    });

    expect(receipt.status, 'Pending');
    expect(receipt.classification, 'Pending');
    expect(receipt.fakeProbability, 0);
  });
}
