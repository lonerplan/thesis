import 'dart:typed_data';

/// Represents a receipt and its associated Supabase analysis result.
class ReceiptModel {
  ReceiptModel({
    required this.id,
    required this.walletName,
    required this.fileName,
    required this.uploadedAt,
    required this.analysisDate,
    required this.classification,
    required this.fakeProbability,
    required this.imagePath,
    this.status = 'Analyzed',
    this.textClassification = 'Likely Genuine',
    this.imageClassification = 'Potentially Forged',
    this.detectedIssues = const [],
    this.extractedText = 'Sample reference number: 1111-2222-3333',
    this.note = 'This is demo data and not a real backend result.',
    this.previewBytes,
  });

  /// Unique local receipt identifier.
  final String id;

  /// E-wallet name selected by the user before analysis.
  final String walletName;

  /// File name associated with the receipt screenshot on the device.
  final String fileName;

  /// Date when the user uploaded the receipt image.
  final DateTime uploadedAt;

  /// Date when the mock analysis was performed.
  final DateTime analysisDate;

  /// Final classification label for the mock detection result.
  final String classification;

  /// Final fake probability value for the simulated classification.
  final double fakeProbability;

  /// Supabase Storage object path for the uploaded receipt screenshot.
  final String imagePath;

  /// Receipt row status from Supabase.
  final String status;

  /// Text-only prediction label for the receipt.
  final String textClassification;

  /// Image-only prediction label for the receipt preview.
  final String imageClassification;

  /// Forensic observations produced by the analysis engine.
  final List<String> detectedIssues;

  /// Short extracted text snippet, when available.
  final String extractedText;

  /// Human-readable note that clarifies the demo-only nature of the output.
  final String note;

  /// Optional byte data for rendering preview images when available.
  final Uint8List? previewBytes;

  /// Serializes the receipt to a JSON-compatible structure.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'walletName': walletName,
      'fileName': fileName,
      'uploadedAt': uploadedAt.toIso8601String(),
      'analysisDate': analysisDate.toIso8601String(),
      'classification': classification,
      'fakeProbability': fakeProbability,
      'imagePath': imagePath,
      'status': status,
      'textClassification': textClassification,
      'imageClassification': imageClassification,
      'detectedIssues': detectedIssues,
      'extractedText': extractedText,
      'note': note,
    };
  }

  /// Builds a receipt model from a JSON-like object.
  factory ReceiptModel.fromJson(Map<String, dynamic> json) {
    return ReceiptModel(
      id: json['id'] as String,
      walletName: json['walletName'] as String,
      fileName: json['fileName'] as String,
      uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      analysisDate: DateTime.parse(json['analysisDate'] as String),
      classification: json['classification'] as String,
      fakeProbability: (json['fakeProbability'] as num).toDouble(),
      imagePath: json['imagePath'] as String,
      status: json['status'] as String? ?? 'Analyzed',
      textClassification: json['textClassification'] as String? ?? 'Likely Genuine',
      imageClassification: json['imageClassification'] as String? ?? 'Potentially Forged',
      detectedIssues: List<String>.from(json['detectedIssues'] ?? const []),
      extractedText: json['extractedText'] as String? ?? 'Sample reference number: 1111-2222-3333',
      note: json['note'] as String? ?? 'This is demo data and not a real backend result.',
    );
  }

  /// Builds a receipt from the nested Supabase receipt/detection query.
  factory ReceiptModel.fromSupabaseRow(Map<String, dynamic> row) {
    final rawResults = row['detection_results'];
    final result = rawResults is List && rawResults.isNotEmpty
        ? Map<String, dynamic>.from(rawResults.first as Map)
        : null;
    final imagePath = row['image_path'] as String;
    final status = row['status'] as String? ?? 'Pending';
    final finalResult = result?['final_result'] as String?;
    final classification = switch (finalResult) {
      'Authentic' => 'Likely Genuine',
      'Fake' => 'Potentially Forged',
      'Inconclusive' => 'Inconclusive',
      _ => status == 'Analyzed' ? 'Inconclusive' : status,
    };
    final uploadedAt = DateTime.parse(row['uploaded_at'] as String);

    return ReceiptModel(
      id: row['id'] as String,
      walletName: row['wallet_type'] as String,
      fileName: imagePath.split('/').last,
      uploadedAt: uploadedAt,
      analysisDate: result?['analyzed_at'] is String
          ? DateTime.parse(result!['analyzed_at'] as String)
          : uploadedAt,
      classification: classification,
      fakeProbability:
          (result?['fake_probability'] as num?)?.toDouble() ?? 0,
      imagePath: imagePath,
      status: status,
      textClassification: result?['text_result'] as String? ?? 'Pending',
      imageClassification: result?['image_result'] as String? ?? 'Pending',
      detectedIssues: const [],
      extractedText: '',
      note: '',
    );
  }
}
