import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../models/detection_result_model.dart';
import '../../models/receipt_model.dart';

/// Reads and writes app-wide receipts and image objects in Supabase.
class ReceiptRepository {
  ReceiptRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// Returns all receipts visible to the app.
  Future<List<ReceiptModel>> getAllReceipts() async {
    try {
      final rows = await _client
          .from('receipts')
          .select('*, detection_results(*)')
          .order('uploaded_at', ascending: false);

      return (rows as List)
          .map(
            (row) => ReceiptModel.fromSupabaseRow(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList();
    } on PostgrestException catch (error) {
      throw ReceiptDataAccessException(error.code);
    }
  }

  /// Retrieves one visible receipt by its database identifier.
  Future<ReceiptModel?> getReceiptById(String id) async {
    try {
      final row = await _client
          .from('receipts')
          .select('*, detection_results(*)')
          .eq('id', id)
          .maybeSingle();

      if (row == null) {
        return null;
      }
      return ReceiptModel.fromSupabaseRow(row);
    } on PostgrestException catch (error) {
      throw ReceiptDataAccessException(error.code);
    }
  }

  /// Uploads a screenshot and stores its receipt and analysis result.
  Future<ReceiptModel> addAnalyzedReceipt({
    required String walletName,
    required String fileName,
    required Uint8List imageBytes,
    required DetectionResultModel result,
  }) async {
    final safeFileName = fileName.replaceAll(
      RegExp(r'[^A-Za-z0-9._-]'),
      '_',
    );
    final imagePath =
        'shared/${DateTime.now().toUtc().microsecondsSinceEpoch}_$safeFileName';

    await _client.storage
        .from(SupabaseConfig.receiptBucket)
        .uploadBinary(
          imagePath,
          imageBytes,
          fileOptions: FileOptions(contentType: _contentType(fileName)),
        );

    final receiptRow = await _client
        .from('receipts')
        .insert({
          'wallet_type': walletName,
          'image_path': imagePath,
          'status': 'Pending',
        })
        .select('id, uploaded_at')
        .single();
    final receiptId = receiptRow['id'] as String;

    try {
      await _client.from('detection_results').insert({
        'receipt_id': receiptId,
        'text_result': result.textClassification,
        'image_result': result.imageClassification,
        'fake_probability': result.fakeProbability,
        'final_result': _databaseResult(result.finalClassification),
        'analyzed_at': result.analyzedAt.toUtc().toIso8601String(),
      });
      await _client
          .from('receipts')
          .update({'status': 'Analyzed'})
          .eq('id', receiptId);
    } catch (_) {
      await _client
          .from('receipts')
          .update({'status': 'Failed'})
          .eq('id', receiptId);
      rethrow;
    }

    return ReceiptModel(
      id: receiptId,
      walletName: walletName,
      fileName: fileName,
      uploadedAt: DateTime.parse(receiptRow['uploaded_at'] as String),
      analysisDate: result.analyzedAt,
      classification: result.finalClassification,
      fakeProbability: result.fakeProbability,
      imagePath: imagePath,
      status: 'Analyzed',
      textClassification: result.textClassification,
      imageClassification: result.imageClassification,
      detectedIssues: result.issues,
      extractedText: result.extractedText,
      note: '',
    );
  }

  /// Creates a short-lived URL for a private receipt image.
  Future<String> createImageUrl(String imagePath) {
    return _client.storage
        .from(SupabaseConfig.receiptBucket)
        .createSignedUrl(imagePath, 60 * 60);
  }

  String _databaseResult(String classification) {
    return switch (classification) {
      'Likely Genuine' => 'Authentic',
      'Potentially Forged' => 'Fake',
      _ => 'Inconclusive',
    };
  }

  String _contentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'application/octet-stream',
    };
  }
}

class ReceiptDataAccessException implements Exception {
  ReceiptDataAccessException(this.code);

  final String? code;

  @override
  String toString() {
    return code == '42501'
        ? 'Database permission denied. Run supabase/permissions_fix.sql in the Supabase SQL Editor.'
        : 'Unable to access receipt data${code == null ? '.' : ' (code $code).'}';
  }
}
