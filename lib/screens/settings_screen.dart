import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatelessWidget {
  final StorageService storage;

  const SettingsScreen({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    final user = storage.getUser();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account section
            const Text(
              'ACCOUNT',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _buildSettingTile(
              'Addiction type',
              user?.addictionType ?? 'Not set',
              onTap: () {},
            ),
            _buildSettingTile(
              'Day count',
              '${user?.dayCount ?? 0} days',
              onTap: () {},
            ),
            _buildSettingTile(
              'Notifications',
              'On',
              onTap: () {},
            ),

            const SizedBox(height: 32),

            // Premium upsell
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryAccent.withOpacity(0.2),
                    AppTheme.meToo.withOpacity(0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryAccent.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.star, color: AppTheme.primaryAccent, size: 32),
                  const SizedBox(height: 12),
                  const Text(
                    'UPGRADE TO PREMIUM',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PremiumFeature('Unlimited journeys'),
                      _PremiumFeature('Podcast mode (Higgs voices)'),
                      _PremiumFeature('Offline downloads'),
                      _PremiumFeature('Skip time-locks'),
                      _PremiumFeature('No ads'),
                      _PremiumFeature('Journal feature'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '\$4.99/month',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'or \$29.99 lifetime',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Implement IAP
                      },
                      child: const Text('Upgrade Now'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Podcast settings
            const Text(
              'PODCAST SETTINGS',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _buildSettingTile(
              'Voice style',
              'Calm',
              onTap: () {},
              isPremium: true,
            ),
            _buildSettingTile(
              'Auto-play next entry',
              'On',
              onTap: () {},
            ),
            _buildSettingTile(
              'Download for offline',
              '',
              onTap: () {},
              isPremium: true,
            ),

            const SizedBox(height: 32),

            // Data section
            const Text(
              'DATA',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _buildSettingTile(
              'Export my journal',
              '',
              onTap: () {},
            ),
            _buildSettingTile(
              'Reset streak',
              '',
              onTap: () => _showResetDialog(context),
              isDestructive: true,
            ),
            _buildSettingTile(
              'Delete all data',
              '',
              onTap: () => _showDeleteDialog(context),
              isDestructive: true,
            ),

            const SizedBox(height: 32),

            // About
            _buildSettingTile('About Recovery Mirror', '', onTap: () {}),
            _buildSettingTile('Privacy Policy', '', onTap: () {}),
            _buildSettingTile('Terms of Service', '', onTap: () {}),

            const SizedBox(height: 32),

            // Version
            const Center(
              child: Text(
                'Version 1.0.0',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    String title,
    String value, {
    required VoidCallback onTap,
    bool isPremium = false,
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              color: isDestructive ? AppTheme.relapseRed : AppTheme.textPrimary,
            ),
          ),
          if (isPremium) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryAccent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value.isNotEmpty)
            Text(value, style: const TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
        ],
      ),
      onTap: onTap,
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text('Reset Streak?'),
        content: const Text('This will set your day count back to 0.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              storage.resetStreak();
              Navigator.pop(context);
            },
            child: const Text('Reset', style: TextStyle(color: AppTheme.relapseRed)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardBackground,
        title: const Text('Delete All Data?'),
        content: const Text('This will permanently delete all your data including journal entries.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              storage.clearAll();
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.relapseRed)),
          ),
        ],
      ),
    );
  }
}

class _PremiumFeature extends StatelessWidget {
  final String text;
  const _PremiumFeature(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check, color: AppTheme.recoveryGreen, size: 16),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}
