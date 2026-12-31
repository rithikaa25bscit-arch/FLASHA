import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/achievements_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(achievementsProvider);
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Achievements & Streaks')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(
                  child: Row(
                    children: [
                      Expanded(
                        child: FlashaCard(
                          gradient: AppTheme.accentGradient,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${data.learningPoints}',
                                style: textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Learning Points',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FlashaCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: Colors.deepOrange,
                                size: 28,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${data.streakDays} days',
                                style: textTheme.headlineMedium,
                              ),
                              Text(
                                'Daily Streak',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedEntry(
                  delayMs: 50,
                  child: FlashaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily & Weekly Goals', style: textTheme.titleMedium),
                        const SizedBox(height: 12),
                        Text('Daily Goal (10 words)', style: textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: data.dailyGoalProgress,
                            minHeight: 8,
                            backgroundColor:
                                AppTheme.primaryPurple.withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryPurple,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Weekly Goal (50 words)', style: textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: data.weeklyGoalProgress,
                            minHeight: 8,
                            backgroundColor:
                                AppTheme.primaryBlue.withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Badges', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: data.badges.length,
                  itemBuilder: (context, index) {
                    final badge = data.badges[index];
                    return AnimatedEntry(
                      delayMs: (index * 40).clamp(0, 240),
                      child: FlashaCard(
                        padding: const EdgeInsets.all(16),
                        child: Opacity(
                          opacity: badge.isUnlocked ? 1.0 : 0.45,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: badge.isUnlocked
                                      ? AppTheme.accentGradient
                                      : null,
                                  color: badge.isUnlocked
                                      ? null
                                      : Colors.grey.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  badge.icon,
                                  color: badge.isUnlocked
                                      ? Colors.white
                                      : Colors.grey,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                badge.title,
                                style: textTheme.titleMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                badge.isUnlocked ? 'Unlocked' : 'Locked',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 12,
                                  color: badge.isUnlocked
                                      ? AppTheme.primaryPurple
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
