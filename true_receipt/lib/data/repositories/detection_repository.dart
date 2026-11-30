import '../../models/detection_result_model.dart';
import '../mock/mock_results.dart';

/// Stores detection records in memory for demo application behavior.
class DetectionRepository {
  DetectionRepository();

  /// Returns all mock detection records available for the current user.
  List<DetectionResultModel> getAllResults() {
    return List<DetectionResultModel>.from(MockResults.results);
  }

  /// Retrieves one detection record by its receipt identifier.
  DetectionResultModel? getResultByReceiptId(String receiptId) {
    try {
      return MockResults.results.firstWhere(
        (result) => result.receiptId == receiptId,
      );
    } on StateError {
      return null;
    }
  }

  /// Persists a newly generated result in the mock dataset.
  DetectionResultModel saveResult(DetectionResultModel result) {
    final updated = List<DetectionResultModel>.from(MockResults.results)..add(result);
    // TODO: Replace this in-memory list with a Supabase result store.
    return updated.last;
  }
}
