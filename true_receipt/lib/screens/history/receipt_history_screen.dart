import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/receipt_model.dart';
import '../../routes/app_routes.dart';
import '../../services/receipt_service.dart';
import '../../widgets/receipt_card.dart';

/// Shows a searchable and filterable list of previously analyzed receipts.
class ReceiptHistoryScreen extends StatefulWidget {
  const ReceiptHistoryScreen({super.key});

  @override
  State<ReceiptHistoryScreen> createState() => _ReceiptHistoryScreenState();
}

class _ReceiptHistoryScreenState extends State<ReceiptHistoryScreen> {
  final ReceiptService _receiptService = ReceiptService();
  final TextEditingController _searchController = TextEditingController();
  late final Future<List<ReceiptModel>> _receiptsFuture;
  String _selectedWalletFilter = 'All';
  String _selectedClassificationFilter = 'All';
  bool _sortNewestFirst = true;

  @override
  void initState() {
    super.initState();
    _receiptsFuture = _receiptService.getReceiptHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filters and sorts the receipts returned from Supabase.
  List<ReceiptModel> _getFilteredReceipts(List<ReceiptModel> receipts) {
    final query = _searchController.text.toLowerCase();
    final data = receipts.where((receipt) {
      final walletMatches =
          _selectedWalletFilter == 'All' ||
          receipt.walletName == _selectedWalletFilter;
      final classificationMatches =
          _selectedClassificationFilter == 'All' ||
          (receipt.classification.toLowerCase() ==
              _selectedClassificationFilter.toLowerCase());
      final queryMatches =
          query.isEmpty ||
          receipt.walletName.toLowerCase().contains(query) ||
          receipt.classification.toLowerCase().contains(query) ||
          receipt.fileName.toLowerCase().contains(query);

      return walletMatches && classificationMatches && queryMatches;
    }).toList();

    data.sort((a, b) {
      if (_sortNewestFirst) {
        return b.analysisDate.compareTo(a.analysisDate);
      }
      return a.analysisDate.compareTo(b.analysisDate);
    });

    return data;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt History')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Search receipts',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedWalletFilter,
                      decoration: const InputDecoration(labelText: 'Wallet'),
                      items: const ['All', 'GCash', 'Maya', 'GoTyme']
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedWalletFilter = value ?? 'All');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedClassificationFilter,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items:
                          const [
                                'All',
                                'Likely Genuine',
                                'Potentially Forged',
                                'Inconclusive',
                                'Pending',
                                'Failed',
                              ]
                              .map(
                                (value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                ),
                              )
                              .toList(),
                      onChanged: (value) {
                        setState(
                          () => _selectedClassificationFilter = value ?? 'All',
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _sortNewestFirst = !_sortNewestFirst),
                  icon: Icon(
                    _sortNewestFirst
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                  ),
                  label: Text(
                    _sortNewestFirst ? 'Newest first' : 'Oldest first',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<ReceiptModel>>(
                  future: _receiptsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Database access unavailable.\nRun supabase/permissions_fix.sql in Supabase.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final filteredReceipts =
                        _getFilteredReceipts(snapshot.data!);
                    if (filteredReceipts.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 52,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 12),
                            Text('No receipt analyses yet.'),
                            SizedBox(height: 8),
                            Text(
                              'Upload your first receipt to begin analyzing.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.secondaryText),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredReceipts.length,
                      itemBuilder: (context, index) {
                        final receipt = filteredReceipts[index];
                        return ReceiptCard(
                          receipt: receipt,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.receiptDetails,
                              arguments: {'receiptId': receipt.id},
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
