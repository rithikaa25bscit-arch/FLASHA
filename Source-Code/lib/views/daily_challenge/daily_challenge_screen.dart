import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/daily_challenge_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class DailyChallengeScreen extends ConsumerWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dailyChallengeViewModelProvider);
    final notifier = ref.read(dailyChallengeViewModelProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Daily Challenge')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: state.isCompletedToday
                ? _CompletedView(state: state, textTheme: textTheme)
                : _ActiveChallengeView(
                    state: state,
                    onSelectOption: notifier.selectOption,
                    onNext: notifier.nextQuestion,
                    textTheme: textTheme,
                  ),
          ),
        ),
      ),
    );
  }
}

class _ActiveChallengeView extends StatelessWidget {
  const _ActiveChallengeView({
    required this.state,
    required this.onSelectOption,
    required this.onNext,
    required this.textTheme,
  });

  final DailyChallengeState state;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onNext;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion;
    final total = state.questions.length;
    final current = state.currentIndex + 1;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Question $current of $total', style: textTheme.titleMedium),
            Text(
              'Score: ${state.score}',
              style: textTheme.titleMedium?.copyWith(
                color: AppTheme.primaryPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: current / total,
            minHeight: 8,
            backgroundColor: AppTheme.primaryPurple.withValues(alpha: 0.15),
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppTheme.primaryPurple,
            ),
          ),
        ),
        const SizedBox(height: 20),
        AnimatedEntry(
          key: ValueKey(state.currentIndex),
          child: FlashaCard(
            gradient: AppTheme.accentGradient,
            child: Text(
              question.prompt,
              style: textTheme.titleLarge?.copyWith(
                color: Colors.white,
                height: 1.4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(question.options.length, (index) {
          final isSelected = state.selectedOptionIndex == index;
          final isCorrect = index == question.correctIndex;
          final isAnswered = state.isAnswered;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FlashaCard(
              onTap: isAnswered ? null : () => onSelectOption(index),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question.options[index],
                      style: textTheme.titleMedium,
                    ),
                  ),
                  if (isAnswered && isCorrect)
                    const Icon(Icons.check_circle_rounded, color: Colors.green)
                  else if (isAnswered && isSelected)
                    const Icon(Icons.cancel_rounded, color: Colors.redAccent),
                ],
              ),
            ),
          );
        }),
        if (state.isAnswered) ...[
          const SizedBox(height: 8),
          FlashaCard(
            child: Text(question.explanation, style: textTheme.bodyMedium),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onNext,
            child: Text(
              current == total ? 'Complete Challenge' : 'Next Question',
            ),
          ),
        ],
      ],
    );
  }
}

class _CompletedView extends StatelessWidget {
  const _CompletedView({
    required this.state,
    required this.textTheme,
  });

  final DailyChallengeState state;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AnimatedEntry(
          child: FlashaCard(
            gradient: AppTheme.accentGradient,
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 14),
                Text(
                  'Today\'s Challenge Completed!',
                  style: textTheme.titleLarge?.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Score: ${state.score} / ${state.questions.length}',
                  style: textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Come back tomorrow for a new challenge.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.history.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Challenge History', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          ...state.history.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FlashaCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: AppTheme.primaryPurple,
                    ),
                    const SizedBox(width: 12),
                    Text(entry, style: textTheme.titleMedium),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
