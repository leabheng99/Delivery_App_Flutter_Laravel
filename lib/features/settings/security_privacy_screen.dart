import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/biometric_service.dart';

class SecurityPrivacyScreen extends StatefulWidget {
  const SecurityPrivacyScreen({super.key});

  @override
  State<SecurityPrivacyScreen> createState() => _SecurityPrivacyScreenState();
}

class _SecurityPrivacyScreenState extends State<SecurityPrivacyScreen> {
  bool _isBiometricEnabled = false;
  bool _isLocationEnabled = true;
  bool _isBiometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final available = await BiometricService.isAvailable();
    final enabled = await BiometricService.isBiometricEnabled();
    setState(() {
      _isBiometricAvailable = available;
      _isBiometricEnabled = enabled;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      // Ask user to authenticate before enabling
      final authenticated = await BiometricService.authenticate();
      if (!authenticated) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Biometric authentication failed. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
      await BiometricService.setBiometricEnabled(true);
      setState(() => _isBiometricEnabled = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Biometric Login enabled successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      await BiometricService.setBiometricEnabled(false);
      setState(() => _isBiometricEnabled = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric Login disabled.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Security & Privacy')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        children: [
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Change Password coming soon')),
              );
            },
          ),
          ListTile(
            leading: Icon(
              Icons.fingerprint,
              color: _isBiometricAvailable ? null : Colors.grey,
            ),
            title: const Text('Biometric Login'),
            subtitle: _isBiometricAvailable
                ? null
                : const Text(
                    'No biometrics enrolled on this device',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
            trailing: Switch(
              value: _isBiometricEnabled,
              onChanged: _isBiometricAvailable ? _toggleBiometric : null,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Two-Factor Authentication'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Two-Factor Authentication coming soon')),
              );
            },
          ),
          const Divider(height: 32),
          Text('Privacy', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: AppConstants.spacingM),
          ListTile(
            leading: const Icon(Icons.my_location),
            title: const Text('Location Services'),
            trailing: Switch(
              value: _isLocationEnabled,
              onChanged: (v) {
                setState(() {
                  _isLocationEnabled = v;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
