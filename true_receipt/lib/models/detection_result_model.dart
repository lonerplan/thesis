/// Holds the simulated detection output shown in the analysis result screen.
class DetectionResultModel {
  DetectionResultModel({
    required this.receiptId,
    required this.walletName,
    required this.finalClassification,
    required this.fakeProbability,
    required this.textClassification,
    required this.imageClassification,
    required this.textFakeProbability,
    required this.imageFakeProbability,
    required this.finalTextPrediction,
    required this.finalImagePrediction,
    required this.combinedPrediction,
    required this.issues,
    required this.analyzedAt,
    this.extractedText = 'Sample extracted reference line: 1111-2222-3333',
    this.receiptImagePath = 'mock_receipt.jpg',
  });

  /// Linked receipt identifier used for history and detail retrieval.
  final String receiptId;

  /// Selected e-wallet platform for the analyzed image.
  final String walletName;

  /// Final classification produced by the mock combination of predictions.
  final String finalClassification;

  /// Final fake probability score in percent.
  final double fakeProbability;

  /// Text-only classification label.
  final String textClassification;

  /// Image-only classification label.
  final String imageClassification;

  /// Text detection estimate of forgery probability.
  final double textFakeProbability;

  /// Image detection estimate of forgery probability.
  final double imageFakeProbability;

  /// Text prediction result passed to the final combined evaluation.
  final String finalTextPrediction;

  /// Image prediction result passed to the final combined evaluation.
  final String finalImagePrediction;

  /// Combined classification result before final scoring.
  final String combinedPrediction;

  /// Detected forensic issues displayed on the result screen.
  final List<String> issues;

  /// Time the mock analysis concluded.
  final DateTime analyzedAt;

  /// Displayed excerpt from the extracted receipt content.
  final String extractedText;

  /// Path or key for the associated receipt image preview.
  final String receiptImagePath;

  /// Serializes the model into a JSON-like map.
  Map<String, dynamic> toJson() {
    return {
      'receiptId': receiptId,
      'walletName': walletName,
      'finalClassification': finalClassification,
      'fakeProbability': fakeProbability,
      'textClassification': textClassification,
      'imageClassification': imageClassification,
      'textFakeProbability': textFakeProbability,
      'imageFakeProbability': imageFakeProbability,
      'finalTextPrediction': finalTextPrediction,
      'finalImagePrediction': finalImagePrediction,
      'combinedPrediction': combinedPrediction,
      'issues': issues,
      'analyzedAt': analyzedAt.toIso8601String(),
      'extractedText': extractedText,
      'receiptImagePath': receiptImagePath,
    };
  }

  /// Creates a detection result from a JSON-like source.
  factory DetectionResultModel.fromJson(Map<String, dynamic> json) {
    return DetectionResultModel(
      receiptId: json['receiptId'] as String,
      walletName: json['walletName'] as String,
      finalClassification: json['finalClassification'] as String,
      fakeProbability: (json['fakeProbability'] as num).toDouble(),
      textClassification: json['textClassification'] as String,
      imageClassification: json['imageClassification'] as String,
      textFakeProbability: (json['textFakeProbability'] as num).toDouble(),
      imageFakeProbability: (json['imageFakeProbability'] as num).toDouble(),
      finalTextPrediction: json['finalTextPrediction'] as String,
      finalImagePrediction: json['finalImagePrediction'] as String,
      combinedPrediction: json['combinedPrediction'] as String,
      issues: List<String>.from(json['issues'] as List<dynamic>),
      analyzedAt: DateTime.parse(json['analyzedAt'] as String),
      extractedText: json['extractedText'] as String? ?? 'Sample extracted reference line: 1111-2222-3333',
      receiptImagePath: json['receiptImagePath'] as String? ?? 'mock_receipt.jpg',
    );
  }
}
