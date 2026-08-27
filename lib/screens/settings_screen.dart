import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/app_theme.dart';
import '../providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _biometricEnabled = false;
  bool _isAuthenticating = false;

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      setState(() => _isAuthenticating = true);
      try {
        final canCheck = await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
        if (!canCheck) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Biometric not available on this device')),
            );
          }
          return;
        }

        final authenticated = await _localAuth.authenticate(
          localizedReason: 'Enable app lock for SmartInterestX',
          biometricOnly: true,
        );

        if (authenticated) {
          setState(() => _biometricEnabled = true);
          // You can store this preference in SharedPreferences / SecureStorage
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isAuthenticating = false);
      }
    } else {
      setState(() => _biometricEnabled = false);
    }
  }

  Future<void> _exportData() async {
    final txAsync = ref.read(allTransactionsProvider);
    final transactions = txAsync.asData?.value ?? [];

    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No transactions to export')),
      );
      return;
    }

    try {
      await ref.read(exportServiceProvider).exportTransactionsToCsv(transactions);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Export ready to share'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: AppTheme.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          // Security Section
          _sectionHeader('Security'),
          SwitchListTile(
            title: const Text('App Lock (Biometric / PIN)'),
            subtitle: const Text('Protect the app with fingerprint or face'),
            value: _biometricEnabled,
            onChanged: _isAuthenticating ? null : _toggleBiometric,
            secondary: const Icon(Icons.fingerprint),
          ),

          const Divider(),

          // Data Section
          _sectionHeader('Data & Backup'),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Export to CSV'),
            subtitle: const Text('Share or save all transactions'),
            onTap: _exportData,
          ),
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined),
            title: const Text('Cloud Backup'),
            subtitle: const Text('Data is already synced with Firebase'),
            trailing: const Icon(Icons.check_circle, color: AppTheme.success),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Your data is automatically backed up to Firebase Firestore')),
              );
            },
          ),

          const Divider(),

          // Notifications Section
          _sectionHeader('Notifications'),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Reminder Settings'),
            subtitle: const Text('1 day / 3 days / 7 days before due date'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // You can expand this into a dedicated screen later
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Reminder Preferences'),
                  content: const Text(
                    'Reminders are automatically scheduled when you set a due date on a transaction.\n\n'
                    'Default: 7 days, 3 days and 1 day before due date.',
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                  ],
                ),
              );
            },
          ),

          const Divider(),

          // About Section
          _sectionHeader('About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('SmartInterestX'),
            subtitle: Text('Version 1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('App Purpose'),
            subtitle: const Text('Loan & Interest Management'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'SmartInterestX',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 SmartInterestX',
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    'A fintech-style mobile application to track loans, calculate interest, '
                    'manage payments and proofs, and get reminders.',
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 32),
          Center(
            child: Text(
              'Made with Flutter + Firebase',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}