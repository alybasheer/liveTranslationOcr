import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transvision/viewmodels/auth_viewmodel.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool autoTranslate = true;
  String selectedLanguage = 'en';
  bool soundEnabled = true;
  bool hapticEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Translation Settings Section
            _buildSectionHeader('Translation Settings'),
            SwitchListTile(
              value: autoTranslate,
              onChanged: (value) => setState(() => autoTranslate = value),
              title: const Text("Auto Translate"),
              subtitle: const Text("Automatically translate captured text"),
              secondary: const Icon(Icons.translate),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text("Default Language"),
              subtitle: Text(_getLanguageName(selectedLanguage)),
              onTap: () => _showLanguageDialog(),
            ),
            const Divider(),

            // Audio & Haptics Section
            _buildSectionHeader('Audio & Haptics'),
            SwitchListTile(
              value: soundEnabled,
              onChanged: (value) => setState(() => soundEnabled = value),
              title: const Text("Sound"),
              subtitle: const Text("Enable audio feedback"),
              secondary: const Icon(Icons.volume_up),
            ),
            SwitchListTile(
              value: hapticEnabled,
              onChanged: (value) => setState(() => hapticEnabled = value),
              title: const Text("Haptic Feedback"),
              subtitle: const Text("Enable vibration feedback"),
              secondary: const Icon(Icons.vibration),
            ),
            const Divider(),

            // Device Settings Section
            _buildSectionHeader('Device'),
            ListTile(
              leading: const Icon(Icons.bluetooth),
              title: const Text("Connected Device"),
              subtitle: const Text("Smart Glasses"),
              onTap: () {},
            ),
            const Divider(),

            // Account Settings Section
            _buildSectionHeader('Account'),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text("Change Password"),
              onTap: () => _showChangePasswordDialog(),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title:
                  const Text("Sign Out", style: TextStyle(color: Colors.red)),
              onTap: () => _showSignOutDialog(),
            ),
            const Divider(),

            // About Section
            _buildSectionHeader('About'),
            const ListTile(
              leading: Icon(Icons.info),
              title: Text("App Version"),
              subtitle: Text("1.0.0"),
            ),
            ListTile(
              leading: const Icon(Icons.policy),
              title: const Text("Privacy Policy"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text("Terms & Conditions"),
              onTap: () {},
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade600,
        ),
      ),
    );
  }

  String _getLanguageName(String code) {
    const languages = {
      'en': 'English',
      'ur': 'Urdu',
      'de': 'German',
      'es': 'Spanish',
      'fr': 'French',
    };
    return languages[code] ?? 'English';
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption('en', 'English'),
              _buildLanguageOption('ur', 'Urdu'),
              _buildLanguageOption('de', 'German'),
              _buildLanguageOption('es', 'Spanish'),
              _buildLanguageOption('fr', 'French'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String code, String name) {
    return RadioListTile<String>(
      value: code,
      groupValue: selectedLanguage,
      onChanged: (value) {
        setState(() => selectedLanguage = value!);
        Navigator.pop(context);
      },
      title: Text(name),
    );
  }

  void _showChangePasswordDialog() {
    final oldPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPassCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newPassCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmPassCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (newPassCtrl.text != confirmPassCtrl.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match')),
                );
                return;
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password changed successfully')),
              );
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<AuthViewModel>().signOut();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
