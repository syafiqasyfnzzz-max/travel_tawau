import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/services/storage_service.dart';
import 'package:travel_tawau/providers/auth_provider.dart';

/// Settings Screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final storage = StorageService();
    setState(() {
      _notificationsEnabled = storage.getBool('notifications_enabled') ?? true;
      _locationEnabled = storage.getBool('location_enabled') ?? true;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final storage = StorageService();
    await storage.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
      ),
      body: ListView(
        children: [
          // Account Section
          const _SectionHeader(title: 'Account'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Edit Profile'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.grey400),
            onTap: () => Navigator.pushNamed(context, '/edit-profile'),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.grey400),
            onTap: () => Navigator.pushNamed(context, '/forgot-password'),
          ),

          const Divider(),

          // Preferences Section
          const _SectionHeader(title: 'Preferences'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive booking & review updates'),
            value: _notificationsEnabled,
            activeThumbColor: AppTheme.primary,
            onChanged: (v) {
              setState(() => _notificationsEnabled = v);
              _saveSetting('notifications_enabled', v);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.location_on_outlined),
            title: const Text('Location Services'),
            subtitle: const Text('Show nearby destinations'),
            value: _locationEnabled,
            activeThumbColor: AppTheme.primary,
            onChanged: (v) {
              setState(() => _locationEnabled = v);
              _saveSetting('location_enabled', v);
            },
          ),

          const Divider(),

          // Support & About Section
          const _SectionHeader(title: 'Support & About'),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.grey400),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Help & Support'),
                  content: const Text(
                    'For assistance, please contact us at:\n\nsupport@traveltawau.com\n\nWe typically respond within 24 hours.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About TravelTawau'),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.grey400),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'TravelTawau',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.travel_explore,
                    size: 48, color: AppTheme.primary),
                children: const [
                  Text(
                    'Discover the beauty of Tawau — explore destinations, book tours, and share your experiences with fellow travellers.',
                  ),
                ],
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('App Version'),
            trailing: Text('1.0.0', style: AppTheme.bodySmall),
          ),

          const Divider(),

          // Logout & Delete
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.error),
            title: Text('Logout',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.error)),
            onTap: () async {
              final authProvider = context.read<AuthProvider>();
              final navigator = Navigator.of(context);
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Logout',
                          style: TextStyle(color: AppTheme.error)),
                    ),
                  ],
                ),
              );
              if (confirm == true && mounted) {
                await authProvider.logout();
                if (mounted) {
                  navigator.pushNamedAndRemoveUntil('/login', (_) => false);
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: AppTheme.error),
            title: Text('Delete Account',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.error)),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete Account'),
                  content: const Text(
                    'This action is irreversible. All your data will be permanently deleted.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Delete',
                          style: TextStyle(color: AppTheme.error)),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppTheme.spacing32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacing16,
        AppTheme.spacing16,
        AppTheme.spacing16,
        AppTheme.spacing4,
      ),
      child: Text(
        title,
        style: AppTheme.bodySmall.copyWith(
          fontWeight: FontWeight.w600,
          color: AppTheme.grey600,
        ),
      ),
    );
  }
}
