import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_constants.dart';
import '../../providers/theme_provider.dart';

/// Settings Screen
/// 
/// Displays app settings including theme toggle, notifications,
/// privacy, and other app preferences

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return ListView(
            children: [
              // Appearance Section
              _buildSectionHeader(context, 'Appearance'),
              _buildThemeToggle(context, themeProvider),
              const Divider(),
              
              // Notifications Section
              _buildSectionHeader(context, AppStrings.notifications),
              _buildSwitchTile(
                context,
                icon: Icons.notifications,
                title: 'Push Notifications',
                subtitle: 'Receive notifications for new messages',
                value: true,
                onChanged: (value) {},
              ),
              _buildSwitchTile(
                context,
                icon: Icons.message,
                title: 'Message Sounds',
                subtitle: 'Play sound for new messages',
                value: true,
                onChanged: (value) {},
              ),
              const Divider(),
              
              // Privacy Section
              _buildSectionHeader(context, AppStrings.privacy),
              _buildSettingsTile(
                context,
                icon: Icons.lock,
                title: 'Privacy Settings',
                subtitle: 'Manage your privacy preferences',
                onTap: () {},
              ),
              _buildSettingsTile(
                context,
                icon: Icons.block,
                title: 'Blocked Users',
                subtitle: 'Manage blocked users',
                onTap: () {},
              ),
              const Divider(),
              
              // Storage Section
              _buildSectionHeader(context, 'Storage'),
              _buildSettingsTile(
                context,
                icon: Icons.cleaning_services,
                title: AppStrings.clearCache,
                subtitle: 'Clear app cache and temporary files',
                onTap: () {},
              ),
              const Divider(),
              
              // About Section
              _buildSectionHeader(context, AppStrings.aboutApp),
              _buildSettingsTile(
                context,
                icon: Icons.info,
                title: 'App Version',
                subtitle: '1.0.0',
                onTap: () {},
              ),
              _buildSettingsTile(
                context,
                icon: Icons.help,
                title: AppStrings.help,
                subtitle: 'Get help and support',
                onTap: () {},
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildThemeToggle(BuildContext context, ThemeProvider themeProvider) {
    return ListTile(
      leading: const Icon(Icons.dark_mode),
      title: const Text(AppStrings.darkMode),
      subtitle: Text(_getThemeModeText(themeProvider.themeMode)),
      trailing: SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(
            value: ThemeMode.light,
            label: Text('Light'),
            icon: Icon(Icons.light_mode),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            label: Text('Dark'),
            icon: Icon(Icons.dark_mode),
          ),
          ButtonSegment(
            value: ThemeMode.system,
            label: Text('Auto'),
            icon: Icon(Icons.brightness_auto),
          ),
        ],
        selected: {themeProvider.themeMode},
        onSelectionChanged: (Set<ThemeMode> newSelection) {
          themeProvider.setThemeMode(newSelection.first);
        },
      ),
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light mode enabled';
      case ThemeMode.dark:
        return 'Dark mode enabled';
      case ThemeMode.system:
        return 'Follow system theme';
    }
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
