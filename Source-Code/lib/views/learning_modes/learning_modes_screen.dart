import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/learning_modes_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class LearningModesScreen extends ConsumerWidget {
  const LearningModesScreen({super.key});

  IconData _iconForMode(LearningModeType type) {
    switch (type) {
      case LearningModeType.beginner:
        return Icons.eco_rounded;
      case LearningModeType.intermediate:
        return Icons.trending_up_rounded;
      case LearningModeType.advanced:
        return Icons.auto_awesome_rounded;
      case LearningModeType.dailyVocabulary:
        return Icons.today_rounded;
      case LearningModeType.revision:
        return Icons.refresh_rounded;
      case LearningModeType.randomWord:
        return Icons.shuffle_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learningModesViewModelProvider);
    final notifier = ref.read(learningModesViewModelProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final modes = state.filteredModes;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Learning Modes')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                SizedBox(
                  height: 52,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    children: LearningDifficulty.values.map((difficulty) {
                      final label = difficulty.name[0].toUpperCase() +
                          difficulty.name.substring(1);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: state.selectedDifficulty == difficulty,
                          onSelected: (_) =>
                              notifier.setDifficultyFilter(difficulty),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: modes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final mode = modes[index];
                      final completed = state.progressByMode[mode.type] ?? 0;
                      final total = mode.wordCount;
                      final progress = total == 0
                          ? 0.0
                          : (completed / total).clamp(0.0, 1.0);

                      return AnimatedEntry(
                        delayMs: index * 40,
                        child: FlashaCard(
                          onTap: () async {
                            await notifier.selectMode(mode.type);
                            if (context.mounted) {
                              context.go('/flashcards');
                            }
                          },
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.accentGradient,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  _iconForMode(mode.type),
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          mode.title,
                                          style: textTheme.titleMedium,
                                        ),
                                        Text(
                                          '$total words',
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.primaryPurple,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      mode.subtitle,
                                      style: textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 6,
                                        backgroundColor: AppTheme.primaryPurple
                                            .withValues(alpha: 0.15),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          AppTheme.primaryPurple,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      );
                    },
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
