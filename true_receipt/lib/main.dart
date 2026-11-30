import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_theme_mode.dart';
import 'routes/app_routes.dart';
import 'screens/analysis/analysis_loading_screen.dart';
import 'screens/dashboard/home_dashboard_screen.dart';
import 'screens/history/receipt_details_screen.dart';
import 'screens/history/receipt_history_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/result/detection_result_screen.dart';
import 'screens/settings/about_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/upload/receipt_preview_screen.dart';
import 'screens/upload/upload_receipt_screen.dart';

/// Initializes the Flutter application and launches the frontend shell.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  runApp(const TrueReceiptApp());
}

/// Root application widget for the TrueReceipt mobile client.
class TrueReceiptApp extends StatelessWidget {
  const TrueReceiptApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppThemeMode.isDarkMode,
      builder: (context, isDarkMode, _) {
        return MaterialApp(
          title: 'TrueReceipt',
          debugShowCheckedModeBanner: false,
          theme: isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
          home: const HomeDashboardScreen(),
          routes: {
            AppRoutes.onboarding: (context) => const OnboardingScreen(),
            AppRoutes.dashboard: (context) => const HomeDashboardScreen(),
            AppRoutes.uploadReceipt: (context) => const UploadReceiptScreen(),
            AppRoutes.receiptPreview: (context) => const ReceiptPreviewScreen(),
            AppRoutes.analysisLoading: (context) =>
                const AnalysisLoadingScreen(),
            AppRoutes.detectionResult: (context) =>
                const DetectionResultScreen(),
            AppRoutes.receiptHistory: (context) => const ReceiptHistoryScreen(),
            AppRoutes.receiptDetails: (context) => const ReceiptDetailsScreen(),
            AppRoutes.settings: (context) => const SettingsScreen(),
            AppRoutes.about: (context) => const AboutScreen(),
          },
        );
      },
    );
  }
}
