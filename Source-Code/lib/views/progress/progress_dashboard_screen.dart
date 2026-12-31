import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class ProgressDashboardScreen extends ConsumerWidget {
  const ProgressDashboardScreen({super.key});

  static const List<String> _dayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(progressDashboardProvider);
    final textTheme = Theme.of(context).textTheme;
    final dailyProgress =
        (data.learnedWordsCount / data.dailyGoalTarget).clamp(0.0, 1.0);
    final maxWeekly = data.weeklyActivity.fold<int>(
      1,
      (max, v) => v > max ? v : max,
    );

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Progress Dashboard')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.menu_book_rounded,
                          label: 'Total Words',
                          value: '${data.totalWordsStudied}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.check_circle_rounded,
                          label: 'Learned',
                          value: '${data.learnedWordsCount}',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedEntry(
                  delayMs: 50,
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.quiz_rounded,
                          label: 'Quiz Attempts',
                          value: '${data.quizAttempts}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.track_changes_rounded,
                          label: 'Accuracy',
                          value: '${data.accuracyPercent}%',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricCard(
                          icon: Icons.bolt_rounded,
                          label: 'Sessions',
                          value: '${data.completedSessions}',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedEntry(
                  delayMs: 100,
                  child: FlashaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Daily Goal', style: textTheme.titleMedium),
                            Text(
                              '${data.learnedWordsCount} / ${data.dailyGoalTarget} words',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppTheme.primaryPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: dailyProgress,
                            minHeight: 10,
                            backgroundColor:
                                AppTheme.primaryPurple.withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedEntry(
                  delayMs: 140,
                  child: FlashaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weekly Activity', style: textTheme.titleMedium),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 140,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(7, (index) {
                              final count = data.weeklyActivity[index];
                              final ratio = count / maxWeekly;
                              return Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$count',
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Flexible(
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 400),
                                          height: (90 * ratio).clamp(8.0, 90.0),
                                          decoration: BoxDecoration(
                                            gradient: AppTheme.accentGradient,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _dayLabels[index],
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Category Progress', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                ...data.categoryProgress.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FlashaCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.category.name,
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                '${item.learned} / ${item.total}',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: item.ratio,
                              minHeight: 6,
                              backgroundColor: AppTheme.primaryPurple
                                  .withValues(alpha: 0.15),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.primaryPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FlashaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryPurple, size: 22),
          const SizedBox(height: 10),
          Text(value, style: textTheme.titleLarge),
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
