import 'dart:typed_data';

import '../data/repositories/receipt_repository.dart';
import '../models/detection_result_model.dart';
import '../models/receipt_model.dart';

/// Handles Supabase receipt storage and retrieval.
class ReceiptService {
  ReceiptService({ReceiptRepository? repository})
    : _repository = repository ?? ReceiptRepository();

  final ReceiptRepository _repository;

  /// Retrieves receipt history.
  Future<List<ReceiptModel>> getReceiptHistory() {
    return _repository.getAllReceipts();
  }

  /// Returns a complete receipt object for a specific record identifier.
  Future<ReceiptModel?> getReceiptDetail(String id) {
    return _repository.getReceiptById(id);
  }

  /// Uploads a receipt screenshot and saves its analysis to Supabase.
  Future<ReceiptModel> addAnalyzedReceipt({
    required String walletName,
    required String fileName,
    required Uint8List imageBytes,
    required DetectionResultModel result,
  }) {
    return _repository.addAnalyzedReceipt(
      walletName: walletName,
      fileName: fileName,
      imageBytes: imageBytes,
      result: result,
    );
  }

  /// Returns a temporary URL for a private image in Supabase Storage.
  Future<String> createImageUrl(String imagePath) {
    return _repository.createImageUrl(imagePath);
  }
}
