import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme_mode.dart';
import '../../routes/app_routes.dart';

/// Displays application preferences and support options.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Preferences',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: AppThemeMode.isDarkMode,
              builder: (context, isDarkMode, _) {
                return SwitchListTile(
                  title: const Text('Dark mode'),
                  subtitle: const Text('Change the appearance of the app'),
                  value: isDarkMode,
                  onChanged: (value) =>
                      AppThemeMode.isDarkMode.value = value,
                  activeThumbColor: AppColors.primary,
                );
              },
            ),
            SwitchListTile(
              title: const Text('Push notifications'),
              subtitle: const Text('Receive app notifications'),
              value: _notificationsEnabled,
              onChanged: (value) =>
                  setState(() => _notificationsEnabled = value),
              activeThumbColor: AppColors.primary,
            ),
            const Divider(height: 32),
            const Divider(height: 32),
            Text(
              'Legal',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Privacy policy')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Terms and Conditions'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Terms and conditions')),
                );
              },
            ),
            const Divider(height: 32),
            Text(
              'About',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About TrueReceipt'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
            ),
            const ListTile(
              leading: Icon(Icons.app_shortcut_outlined),
              title: Text('App version'),
              trailing: Text('1.0.0'),
            ),
          ],
        ),
      ),
    );
  }
}
