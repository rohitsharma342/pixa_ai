import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _parentalControlsEnabled = false;
  String _selectedLanguage = 'English';
  
  final List<String> _languages = ['English', 'Spanish', 'French', 'German'];

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(),
            const SizedBox(height: 24),
            _buildNotificationSettings(),
            const SizedBox(height: 24),
            _buildLanguageSettings(),
            const SizedBox(height: 24),
            _buildParentalControls(),
            const SizedBox(height: 24),
            _buildSupportSection(),
            const SizedBox(height: 24),
            _buildAccountSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    final user = AuthService.instance.currentUser;
    
    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primary,
              child: user?.profileImage != null
                  ? ClipOval(
                      child: Image.network(
                        user!.profileImage!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Text(
                      user?.name.substring(0, 1).toUpperCase() ?? 'U',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.name ?? 'User',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'user@example.com',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Premium Member',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit, color: AppColors.textLight),
              onPressed: () {
                Get.snackbar(
                  'Coming Soon',
                  'Profile editing will be available soon',
                  backgroundColor: AppColors.primary,
                  colorText: Colors.white,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return _buildSettingsSection(
      title: 'Notifications',
      children: [
        _buildSwitchTile(
          title: 'Push Notifications',
          subtitle: 'Receive lesson reminders and updates',
          value: _notificationsEnabled,
          onChanged: (value) {
            setState(() {
              _notificationsEnabled = value;
            });
          },
        ),
        _buildSwitchTile(
          title: 'Sound Effects',
          subtitle: 'Play sounds for interactions and feedback',
          value: _soundEnabled,
          onChanged: (value) {
            setState(() {
              _soundEnabled = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildLanguageSettings() {
    return _buildSettingsSection(
      title: 'Language & Region',
      children: [
        _buildDropdownTile(
          title: 'App Language',
          subtitle: 'Choose your preferred language',
          value: _selectedLanguage,
          items: _languages,
          onChanged: (value) {
            setState(() {
              _selectedLanguage = value!;
            });
            Get.snackbar(
              'Language Changed',
              'App language changed to $_selectedLanguage',
              backgroundColor: AppColors.success,
              colorText: Colors.white,
            );
          },
        ),
      ],
    );
  }

  Widget _buildParentalControls() {
    return _buildSettingsSection(
      title: 'Parental Controls',
      children: [
        _buildSwitchTile(
          title: 'Enable Parental Controls',
          subtitle: 'Restrict access to certain features',
          value: _parentalControlsEnabled,
          onChanged: (value) {
            setState(() {
              _parentalControlsEnabled = value;
            });
          },
        ),
        if (_parentalControlsEnabled)
          _buildListTile(
            title: 'Set Time Limits',
            subtitle: 'Configure daily usage limits',
            icon: Icons.timer,
            onTap: () {
              Get.snackbar(
                'Coming Soon',
                'Time limits feature will be available soon',
                backgroundColor: AppColors.warning,
                colorText: Colors.white,
              );
            },
          ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return _buildSettingsSection(
      title: 'Help & Support',
      children: [
        _buildListTile(
          title: 'Help Center',
          subtitle: 'Get answers to common questions',
          icon: Icons.help_outline,
          onTap: () {
            Get.snackbar(
              'Help Center',
              'Opening help center...',
              backgroundColor: AppColors.primary,
              colorText: Colors.white,
            );
          },
        ),
        _buildListTile(
          title: 'Contact Support',
          subtitle: 'Send us a message',
          icon: Icons.support_agent,
          onTap: () {
            Get.snackbar(
              'Contact Support',
              'Opening contact form...',
              backgroundColor: AppColors.primary,
              colorText: Colors.white,
            );
          },
        ),
        _buildListTile(
          title: 'Privacy Policy',
          subtitle: 'Read our privacy policy',
          icon: Icons.privacy_tip,
          onTap: () {
            Get.snackbar(
              'Privacy Policy',
              'Opening privacy policy...',
              backgroundColor: AppColors.primary,
              colorText: Colors.white,
            );
          },
        ),
        _buildListTile(
          title: 'Terms of Service',
          subtitle: 'Read our terms of service',
          icon: Icons.description,
          onTap: () {
            Get.snackbar(
              'Terms of Service',
              'Opening terms of service...',
              backgroundColor: AppColors.primary,
              colorText: Colors.white,
            );
          },
        ),
      ],
    );
  }

  Widget _buildAccountSection() {
    return _buildSettingsSection(
      title: 'Account',
      children: [
        _buildListTile(
          title: 'Change Password',
          subtitle: 'Update your account password',
          icon: Icons.lock,
          onTap: () {
            Get.snackbar(
              'Coming Soon',
              'Password change feature will be available soon',
              backgroundColor: AppColors.warning,
              colorText: Colors.white,
            );
          },
        ),
        _buildListTile(
          title: 'Delete Account',
          subtitle: 'Permanently delete your account',
          icon: Icons.delete_forever,
          textColor: AppColors.error,
          onTap: () {
            _showDeleteAccountDialog();
          },
        ),
        _buildListTile(
          title: 'Sign Out',
          subtitle: 'Sign out of your account',
          icon: Icons.logout,
          textColor: AppColors.error,
          onTap: () {
            _showSignOutDialog();
          },
        ),
      ],
    );
  }

  Widget _buildSettingsSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: AppConstants.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? AppColors.textLight),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor ?? AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.textLight,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textLight),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.textLight,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildDropdownTile({
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.textLight,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        underline: const SizedBox.shrink(),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  void _showSignOutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await AuthService.instance.logout();
              Get.offAllNamed('/login');
              Get.snackbar(
                'Signed Out',
                'You have been signed out successfully',
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Feature Coming Soon',
                'Account deletion will be available soon',
                backgroundColor: AppColors.warning,
                colorText: Colors.white,
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}