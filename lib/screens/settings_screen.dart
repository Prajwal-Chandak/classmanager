import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/class_tracker_provider.dart';
import '../providers/theme_provider.dart';
import '../models/class_info.dart';
import '../services/backup_restore_service.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  void _editClassInfo(BuildContext context, ClassTrackerProvider provider) {
    final instCtrl =
        TextEditingController(text: provider.classInfo.institution);
    final deptCtrl = TextEditingController(text: provider.classInfo.department);
    final classCtrl =
        TextEditingController(text: provider.classInfo.className);
    final blockCtrl = TextEditingController(text: provider.classInfo.block);
    final roomCtrl = TextEditingController(text: provider.classInfo.room);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Class Information'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: instCtrl,
                decoration: const InputDecoration(labelText: 'Institution Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: deptCtrl,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: classCtrl,
                decoration: const InputDecoration(labelText: 'Class & Section'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: blockCtrl,
                decoration: const InputDecoration(labelText: 'Block / Building'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: roomCtrl,
                decoration: const InputDecoration(labelText: 'Room Number'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newInfo = ClassInfo(
                institution: instCtrl.text.trim(),
                department: deptCtrl.text.trim(),
                className: classCtrl.text.trim(),
                block: blockCtrl.text.trim(),
                room: roomCtrl.text.trim(),
              );
              provider.updateClassInfo(newInfo);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Class information updated')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassTrackerProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section: Appearance
          _buildSectionHeader('APPEARANCE'),
          Card(
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: const Text('System Default'),
                  secondary: const Icon(Icons.settings_brightness),
                  value: ThemeMode.system,
                  groupValue: themeProvider.themeMode,
                  onChanged: (mode) {
                    if (mode != null) themeProvider.setThemeMode(mode);
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Light Theme'),
                  secondary: const Icon(Icons.light_mode),
                  value: ThemeMode.light,
                  groupValue: themeProvider.themeMode,
                  onChanged: (mode) {
                    if (mode != null) themeProvider.setThemeMode(mode);
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark Theme'),
                  secondary: const Icon(Icons.dark_mode),
                  value: ThemeMode.dark,
                  groupValue: themeProvider.themeMode,
                  onChanged: (mode) {
                    if (mode != null) themeProvider.setThemeMode(mode);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section: Class Identity
          _buildSectionHeader('CLASS & INSTITUTION IDENTITY'),
          Card(
            child: ListTile(
              title: Text(
                provider.classInfo.className,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${provider.classInfo.institution}\n${provider.classInfo.department} · ${provider.classInfo.block} · ${provider.classInfo.room}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              trailing: const Icon(Icons.edit_outlined),
              isThreeLine: true,
              onTap: () => _editClassInfo(context, provider),
            ),
          ),
          const SizedBox(height: 20),

          // Section: Data & Backup
          _buildSectionHeader('DATA, BACKUP & RESTORE'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined,
                      color: AppColors.primary),
                  title: const Text('Backup Database'),
                  subtitle: const Text('Export all students, tasks & records as JSON'),
                  onTap: () async {
                    try {
                      await BackupRestoreService.exportBackup();
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Backup failed: $e')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.settings_backup_restore,
                      color: AppColors.accent),
                  title: const Text('Restore Database'),
                  subtitle: const Text('Import database from a backup JSON file'),
                  onTap: () async {
                    try {
                      final restored =
                          await BackupRestoreService.restoreBackup();
                      if (restored) {
                        await provider.reloadAfterRestore();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Database restored successfully!')),
                          );
                        }
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Restore error: $e')),
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined,
                      color: AppColors.success),
                  title: const Text('Export Students (CSV)'),
                  subtitle: const Text('Share student list as spreadsheet CSV'),
                  onTap: () async {
                    await BackupRestoreService.exportStudentsCsv(
                        provider.allStudents);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined,
                      color: AppColors.danger),
                  title: const Text('Reset All Application Data',
                      style: TextStyle(color: AppColors.danger)),
                  subtitle: const Text('Restore factory defaults & 62 original students'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Reset All Data?'),
                        content: const Text(
                          'This will erase all custom tasks and reload the original 62 student list and default settings.\n\nThis cannot be undone unless you have a backup.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.danger),
                            onPressed: () async {
                              Navigator.pop(ctx);
                              await provider.resetAllData();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('All data reset to defaults')),
                                );
                              }
                            },
                            child: const Text('Reset Everything'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section: About
          _buildSectionHeader('ABOUT APPLICATION'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.school, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Class Tracker',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Version 1.0.0 (Build 1)',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Native Android mobile application built with Flutter & SQLite. Engineered for fast, reliable, local-first offline operation with comprehensive PDF reporting and native sharing.',
                    style: TextStyle(fontSize: 12.5, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
