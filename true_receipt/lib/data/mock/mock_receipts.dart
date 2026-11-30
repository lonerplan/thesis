import '../../models/receipt_model.dart';

/// Holds the receipt history dataset, currently empty until storage is enabled.
class MockReceipts {
  MockReceipts._();

  static List<ReceiptModel> get receipts => const [];
}
