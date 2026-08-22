import 'package:ai_face_sketch/data/address_prefs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/app_colors.dart';
import '../controllers/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _autoSaveEnabled = true;
  String _selectedQuality = 'High';
  String _selectedLanguage = 'English';

  final List<String> _qualityOptions = ['Low', 'Medium', 'High', 'Ultra'];
  final List<String> _languageOptions = [
    'English',
    'Spanish',
    'French',
    'German',
  ];
  TextEditingController _ipController = TextEditingController();
  bool _isEditingIP = false;
  String _savedIP = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadIPAddress();
  }

  Future<void> _loadIPAddress() async {
    final ip = await AddressPrefs.getIPAddress();
    setState(() {
      _savedIP = ip ?? '';
      _ipController.text = _savedIP;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = ThemeController.to.isDarkMode;

      return Scaffold(
        backgroundColor: AppColors.getBackgroundColor(isDark),
        body: Container(
          decoration: BoxDecoration(
            gradient: AppColors.getBackgroundGradient(isDark),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.settings,
                        color: AppColors.primaryOrange,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getTextPrimary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),

                // Settings List
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.getCardColor(isDark),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.getShadow(isDark),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Server IP Address',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.getTextPrimary(isDark),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _ipController,
                                      enabled: _isEditingIP,
                                      style: TextStyle(
                                        color: AppColors.getTextPrimary(isDark),
                                        fontSize: 14,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Enter IP address',
                                        hintStyle: TextStyle(
                                          color: AppColors.getTextSecondary(
                                            isDark,
                                          ),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              vertical: 12,
                                              horizontal: 16,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    onPressed: () async {
                                      if (_isEditingIP) {
                                        await AddressPrefs.setIPAddress(
                                          _ipController.text,
                                        );
                                        FocusScope.of(context).unfocus();
                                        setState(() {
                                          _savedIP = _ipController.text;
                                          _isEditingIP = false;
                                        });
                                      } else {
                                        setState(() => _isEditingIP = true);
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryOrange,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Text(_isEditingIP ? 'Save' : 'Edit',style: TextStyle(color: Colors.white),),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      _buildSettingsSection('General', isDark, [
                        _buildSwitchTile(
                          'Notifications',
                          'Receive notifications for completed sketches',
                          Icons.notifications,
                          _notificationsEnabled,
                          (value) =>
                              setState(() => _notificationsEnabled = value),
                          isDark,
                        ),
                        _buildSwitchTile(
                          'Auto Save',
                          'Automatically save sketches',
                          Icons.save,
                          _autoSaveEnabled,
                          (value) => setState(() => _autoSaveEnabled = value),
                          isDark,
                        ),
                        _buildSwitchTile(
                          'Dark Mode',
                          'Use dark theme',
                          Icons.dark_mode,
                          isDark,
                          (value) => ThemeController.to.toggleTheme(),
                          isDark,
                        ),
                      ]),

                      const SizedBox(height: 24),

                      _buildSettingsSection('Sketch Quality', isDark, [
                        _buildDropdownTile(
                          'Output Quality',
                          'Select sketch quality level',
                          Icons.high_quality,
                          _selectedQuality,
                          _qualityOptions,
                          (value) => setState(() => _selectedQuality = value!),
                          isDark,
                        ),
                      ]),

                      const SizedBox(height: 24),

                      _buildSettingsSection('Language', isDark, [
                        _buildDropdownTile(
                          'App Language',
                          'Choose your preferred language',
                          Icons.language,
                          _selectedLanguage,
                          _languageOptions,
                          (value) => setState(() => _selectedLanguage = value!),
                          isDark,
                        ),
                      ]),

                      const SizedBox(height: 24),

                      _buildSettingsSection('Support', isDark, [
                        _buildListTile(
                          'Help & FAQ',
                          'Get help and answers',
                          Icons.help,
                          () {
                            // Navigate to help screen
                          },
                          isDark,
                        ),
                        _buildListTile(
                          'Contact Support',
                          'Get in touch with our team',
                          Icons.support_agent,
                          () {
                            // Navigate to contact screen
                          },
                          isDark,
                        ),
                        _buildListTile(
                          'About App',
                          'Version 1.0.0',
                          Icons.info,
                          () {
                            // Show about dialog
                          },
                          isDark,
                        ),
                      ]),

                      const SizedBox(height: 24),

                      // Logout Button
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 20),
                        child: ElevatedButton(
                          onPressed: () {
                            // Logout functionality
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: AppColors.backgroundWhite,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSettingsSection(
    String title,
    bool isDark,
    List<Widget> children,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.getCardColor(isDark),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.getShadow(isDark),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.getTextPrimary(isDark),
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    bool isDark,
  ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryOrange, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.getTextPrimary(isDark),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: AppColors.getTextSecondary(isDark),
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primaryOrange,
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> options,
    Function(String?) onChanged,
    bool isDark,
  ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryOrange, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.getTextPrimary(isDark),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: AppColors.getTextSecondary(isDark),
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: onChanged,
        underline: Container(),
        items:
            options.map((String option) {
              return DropdownMenuItem<String>(
                value: option,
                child: Text(
                  option,
                  style: TextStyle(
                    color: AppColors.getTextPrimary(isDark),
                    fontSize: 14,
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildListTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
    bool isDark,
  ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryOrange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryOrange, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.getTextPrimary(isDark),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: AppColors.getTextSecondary(isDark),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: AppColors.getTextLight(isDark),
        size: 16,
      ),
      onTap: onTap,
    );
  }
}
