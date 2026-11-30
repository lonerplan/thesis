import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/receipt_model.dart';
import '../../routes/app_routes.dart';
import '../../services/receipt_service.dart';
import '../../widgets/bottom_navigation.dart';
import '../history/receipt_history_screen.dart';
import '../settings/settings_screen.dart';
import '../upload/upload_receipt_screen.dart';

/// Displays the primary dashboard and provides bottom navigation across the core app screens.
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final ReceiptService _receiptService = ReceiptService();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentPage(),
      bottomNavigationBar: BottomNavigation(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }

  /// Builds the currently active tab screen for the main dashboard shell.
  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return _HomeTab(
          receiptService: _receiptService,
          onNavigateToUpload: () => Navigator.of(context).pushNamed(AppRoutes.uploadReceipt),
          onNavigateToHistory: () => Navigator.of(context).pushNamed(AppRoutes.receiptHistory),
          onNavigateToSettings: () => Navigator.of(context).pushNamed(AppRoutes.settings),
        );
      case 1:
        return const _UploadTab();
      case 2:
        return const _HistoryTab();
      case 3:
        return const _SettingsTab();
      default:
        return _HomeTab(
          receiptService: _receiptService,
          onNavigateToUpload: () => Navigator.of(context).pushNamed(AppRoutes.uploadReceipt),
          onNavigateToHistory: () => Navigator.of(context).pushNamed(AppRoutes.receiptHistory),
          onNavigateToSettings: () => Navigator.of(context).pushNamed(AppRoutes.settings),
        );
    }
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.receiptService,
    required this.onNavigateToUpload,
    required this.onNavigateToHistory,
    required this.onNavigateToSettings,
  });

  /// Provides receipt history for recent activity list rendering.
  final ReceiptService receiptService;

  /// Navigates the user to the upload screen.
  final VoidCallback onNavigateToUpload;

  /// Navigates the user to the history screen.
  final VoidCallback onNavigateToHistory;

  /// Navigates the user to the settings screen.
  final VoidCallback onNavigateToSettings;

  @override
  Widget build(BuildContext context) {
    final receiptsFuture = receiptService.getReceiptHistory();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Protect your transactions today.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.notifications_outlined),
                    ),
                    GestureDetector(
                      onTap: onNavigateToSettings,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.settings_outlined, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Verify a Payment Receipt',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Upload an e-wallet receipt screenshot to check for possible signs of manipulation.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: onNavigateToUpload,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text('Analyze Receipt'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Supported e-wallets',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                Expanded(child: _WalletPill(label: 'GCash')),
                SizedBox(width: 12),
                Expanded(child: _WalletPill(label: 'Maya')),
                SizedBox(width: 12),
                Expanded(child: _WalletPill(label: 'GoTyme')),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Quick statistics',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<ReceiptModel>>(
              future: receiptsFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Database access unavailable. Run supabase/permissions_fix.sql in Supabase.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.danger,
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator();
                }

                final analyzedReceipts = snapshot.data!
                    .where((receipt) => receipt.status == 'Analyzed')
                    .toList();
                final genuineCount = analyzedReceipts
                    .where((receipt) => receipt.fakeProbability < 50)
                    .length;
                final forgedCount = analyzedReceipts
                    .where((receipt) => receipt.fakeProbability >= 50)
                    .length;

                return Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Total Receipts Analyzed',
                        value: analyzedReceipts.length
                            .toString()
                            .padLeft(2, '0'),
                        accent: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Genuine Receipts',
                        value: genuineCount.toString().padLeft(2, '0'),
                        accent: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Potentially Forged',
                        value: forgedCount.toString().padLeft(2, '0'),
                        accent: AppColors.warning,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Activities',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: onNavigateToHistory,
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<ReceiptModel>>(
              future: receiptsFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Database access unavailable. Run supabase/permissions_fix.sql in Supabase.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.danger,
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const LinearProgressIndicator();
                }

                final recentReceipts = snapshot.data!.take(3);
                if (recentReceipts.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No recent activities yet.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  children: recentReceipts.map((receipt) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: AppColors.primary.withValues(alpha: 0.09),
                            ),
                            child: const Icon(
                              Icons.receipt_long,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  receipt.walletName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${receipt.analysisDate.day}/${receipt.analysisDate.month}/${receipt.analysisDate.year}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.secondaryText,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                receipt.classification,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: receipt.fakeProbability >= 50
                                          ? AppColors.danger
                                          : AppColors.success,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${receipt.fakeProbability.toInt()}%',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletPill extends StatelessWidget {
  const _WalletPill({required this.label});

  /// Name of the supported wallet platform shown in the dashboard summary.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  /// Label describing the mocked quick-stat segment.
  final String label;

  /// Numeric value displayed inside the stat card.
  final String value;

  /// Accent color used to distinguish the stat type.
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadTab extends StatelessWidget {
  const _UploadTab();

  @override
  Widget build(BuildContext context) {
    return const UploadReceiptScreen();
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    return const ReceiptHistoryScreen();
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    return const SettingsScreen();
  }
}
