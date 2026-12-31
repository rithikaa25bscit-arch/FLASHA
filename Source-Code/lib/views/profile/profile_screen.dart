import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/achievements_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfileData profile,
  ) async {
    final nameController = TextEditingController(text: profile.username);
    String selectedLevel = profile.learningLevel;
    int selectedGoal = profile.dailyGoal;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Profile'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedLevel,
                    decoration: const InputDecoration(
                      labelText: 'Learning Level',
                    ),
                    items: const ['Beginner', 'Intermediate', 'Advanced']
                        .map(
                          (level) => DropdownMenuItem(
                            value: level,
                            child: Text(level),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedLevel = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: selectedGoal,
                    decoration: const InputDecoration(
                      labelText: 'Daily Goal (words)',
                    ),
                    items: const [5, 10, 20, 30]
                        .map(
                          (goal) => DropdownMenuItem(
                            value: goal,
                            child: Text('$goal words / day'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedGoal = value);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(profileViewModelProvider.notifier)
                        .updateProfile(
                          username: nameController.text,
                          learningLevel: selectedLevel,
                          dailyGoal: selectedGoal,
                        );
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(profileViewModelProvider);
    final progress = ref.watch(progressDashboardProvider);
    final achievements = ref.watch(achievementsProvider);
    final favoritesCount = ref.watch(favoritesViewModelProvider).length;
    final unlockedCount =
        achievements.badges.where((b) => b.isUnlocked).length;
    final initial =
        profile.username.isNotEmpty ? profile.username[0].toUpperCase() : 'F';

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Profile'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Profile',
              onPressed: () => _showEditDialog(context, ref, profile),
            ),
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => context.push('/settings'),
              tooltip: 'Settings',
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(
                  child: FlashaCard(
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            gradient: AppTheme.accentGradient,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(profile.username, style: textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(profile.email, style: textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(label: Text(profile.learningLevel)),
                            Chip(label: Text('Goal: ${profile.dailyGoal}/day')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedEntry(
                  delayMs: 60,
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.7,
                    children: [
                      _ProfileStatTile(
                        label: 'Words Learned',
                        value: '${progress.learnedWordsCount}',
                        icon: Icons.school_rounded,
                      ),
                      _ProfileStatTile(
                        label: 'Quiz Accuracy',
                        value: '${progress.accuracyPercent}%',
                        icon: Icons.quiz_rounded,
                      ),
                      _ProfileStatTile(
                        label: 'Achievements',
                        value: '$unlockedCount / ${achievements.badges.length}',
                        icon: Icons.emoji_events_rounded,
                      ),
                      _ProfileStatTile(
                        label: 'Favorites',
                        value: '$favoritesCount',
                        icon: Icons.favorite_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => context.push('/favorites'),
                  icon: const Icon(Icons.favorite_outline_rounded),
                  label: const Text('My Favorites'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.push('/progress'),
                  icon: const Icon(Icons.insights_rounded),
                  label: const Text('Progress Dashboard'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.push('/achievements'),
                  icon: const Icon(Icons.emoji_events_outlined),
                  label: const Text('Achievements & Streaks'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.push('/login'),
                  icon: const Icon(Icons.manage_accounts_outlined),
                  label: Text(
                    profile.isGuest ? 'Sign In / Switch Account' : 'Account',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FlashaCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryPurple, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: textTheme.titleMedium),
                Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
