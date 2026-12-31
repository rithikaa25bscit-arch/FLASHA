import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<bool> _confirmDestructiveAction(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final settings = ref.watch(settingsViewModelProvider);
    final notifier = ref.read(settingsViewModelProvider.notifier);
    final user = ref.watch(authViewModelProvider).valueOrNull;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Settings')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(
                  child: FlashaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Appearance', style: textTheme.titleMedium),
                        const SizedBox(height: 12),
                        SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) =>
                              notifier.setThemeMode(selection.first),
                        ),
                        const SizedBox(height: 16),
                        Text('Text Size', style: textTheme.titleMedium),
                        Slider(
                          value: settings.textScale,
                          min: 0.85,
                          max: 1.3,
                          divisions: 3,
                          label: '${(settings.textScale * 100).round()}%',
                          onChanged: notifier.setTextScale,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                AnimatedEntry(
                  delayMs: 50,
                  child: FlashaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Learning & Audio', style: textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(
                          'Pronunciation Speed: ${settings.speechRate.toStringAsFixed(2)}x',
                          style: textTheme.bodyMedium,
                        ),
                        Slider(
                          value: settings.speechRate,
                          min: 0.3,
                          max: 0.7,
                          divisions: 4,
                          onChanged: notifier.setSpeechRate,
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Daily Goal'),
                          trailing: DropdownButton<int>(
                            value: settings.dailyGoal,
                            items: const [5, 10, 20, 30]
                                .map(
                                  (g) => DropdownMenuItem(
                                    value: g,
                                    child: Text('$g words'),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                notifier.setDailyGoal(value);
                              }
                            },
                          ),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Daily Reminders'),
                          value: settings.notificationsEnabled,
                          onChanged: notifier.setNotificationsEnabled,
                        ),
                        if (settings.notificationsEnabled)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.alarm_rounded),
                            title: const Text('Reminder Time'),
                            trailing: Text(
                              settings.reminderTime.format(context),
                              style: textTheme.titleMedium,
                            ),
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: settings.reminderTime,
                              );
                              if (picked != null) {
                                await notifier.setReminderTime(picked);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                AnimatedEntry(
                  delayMs: 100,
                  child: FlashaCard(
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history_rounded),
                          title: const Text('Clear Search History'),
                          onTap: () async {
                            final confirmed = await _confirmDestructiveAction(
                              context,
                              title: 'Clear Search History?',
                              message:
                                  'This will remove all recent dictionary searches.',
                            );
                            if (confirmed) {
                              await notifier.clearSearchHistory();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Search history cleared.'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        const Divider(),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.restart_alt_rounded,
                            color: Colors.redAccent,
                          ),
                          title: const Text('Reset Progress'),
                          onTap: () async {
                            final confirmed = await _confirmDestructiveAction(
                              context,
                              title: 'Reset All Progress?',
                              message:
                                  'This will clear learned words, quiz history, and saved sentences.',
                            );
                            if (confirmed) {
                              await notifier.resetProgress();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Learning progress reset.'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                AnimatedEntry(
                  delayMs: 150,
                  child: FlashaCard(
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.info_outline_rounded),
                          title: const Text('About FLASHA'),
                          subtitle: const Text('Version 1.0.0'),
                          onTap: () => showAboutDialog(
                            context: context,
                            applicationName: 'FLASHA',
                            applicationVersion: '1.0.0',
                            children: const [
                              Text(
                                'Learn words. Build confidence. Communicate better.',
                              ),
                            ],
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.privacy_tip_outlined),
                          title: const Text('Privacy Policy'),
                          subtitle: const Text(
                            'Your learning data stays locally on your device.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (user != null)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryPurple,
                    ),
                    onPressed: () async {
                      await ref.read(authViewModelProvider.notifier).signOut();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Logout'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
