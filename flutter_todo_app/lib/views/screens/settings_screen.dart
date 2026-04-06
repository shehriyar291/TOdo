import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/theme_viewmodel.dart';
import '../../viewmodels/todo_viewmodel.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../widgets/custom_app_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: context.read<ThemeViewModel>().serverUrl,
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Settings'),
      body: Consumer<ThemeViewModel>(
        builder: (context, themeVm, _) {
          return ListView(
            children: [
              // ── Appearance ──────────────────────────────────────────
              _SectionHeader(title: 'Appearance'),
              SwitchListTile(
                secondary: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    themeVm.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                title: const Text('Dark Mode',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                    themeVm.isDarkMode ? 'Dark theme active' : 'Light theme active'),
                value: themeVm.isDarkMode,
                activeColor: AppColors.primary,
                onChanged: (_) => themeVm.toggleTheme(),
              ),

              const Divider(height: 1, indent: 16, endIndent: 16),

              // ── Server ──────────────────────────────────────────────
              _SectionHeader(title: 'Server'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  'API Base URL',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _urlController,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.link_rounded),
                          hintText: 'http://10.0.2.2:3000/api',
                        ),
                        onSubmitted: (_) => _applyUrl(context, themeVm),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _applyUrl(context, themeVm),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.computer_rounded,
                      color: AppColors.secondary, size: 22),
                ),
                title: const Text('Use Android Emulator URL',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text(AppConstants.baseUrl),
                onTap: () {
                  _urlController.text = AppConstants.baseUrl;
                  _applyUrl(context, themeVm);
                },
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.laptop_rounded,
                      color: AppColors.success, size: 22),
                ),
                title: const Text('Use Localhost URL',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text(AppConstants.localUrl),
                onTap: () {
                  _urlController.text = AppConstants.localUrl;
                  _applyUrl(context, themeVm);
                },
              ),

              const Divider(height: 1, indent: 16, endIndent: 16),

              // ── About ───────────────────────────────────────────────
              _SectionHeader(title: 'About'),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.info_rounded,
                      color: AppColors.primary, size: 22),
                ),
                title: const Text(AppConstants.appName,
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Version 1.0.0'),
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.code_rounded,
                      color: AppColors.textSecondary, size: 22),
                ),
                title: const Text('Built with Flutter + Node.js',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Provider • MVVM • REST API'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _applyUrl(BuildContext context, ThemeViewModel themeVm) {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    themeVm.setServerUrl(url);
    // Update the TodoService base URL via the ViewModel
    context.read<TodoViewModel>().service.api.baseUrl = url;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Server URL updated'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 2),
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
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}
