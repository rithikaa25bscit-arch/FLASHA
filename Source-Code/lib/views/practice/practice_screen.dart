import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/quiz_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizViewModelProvider);
    final notifier = ref.read(quizViewModelProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Vocabulary Quiz'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_note_rounded),
              tooltip: 'Sentence Builder',
              onPressed: () => context.push('/sentence-builder'),
            ),
            IconButton(
              icon: const Icon(Icons.school_outlined),
              tooltip: 'Learning Modes',
              onPressed: () => context.push('/learning-modes'),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: quizState.isFinished
                ? _QuizResultsView(
                    score: quizState.score,
                    total: quizState.questions.length,
                    onRestart: notifier.restartQuiz,
                  )
                : _QuizQuestionView(
                    quizState: quizState,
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

class _QuizQuestionView extends StatelessWidget {
  const _QuizQuestionView({
    required this.quizState,
    required this.onSelectOption,
    required this.onNext,
    required this.textTheme,
  });

  final QuizState quizState;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onNext;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final question = quizState.currentQuestion;
    final total = quizState.questions.length;
    final current = quizState.currentIndex + 1;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question $current of $total',
              style: textTheme.titleMedium,
            ),
            Text(
              'Score: ${quizState.score}',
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
          key: ValueKey(quizState.currentIndex),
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
          final isSelected = quizState.selectedOptionIndex == index;
          final isCorrect = index == question.correctIndex;
          final isAnswered = quizState.isAnswered;

          Color? borderColor;
          IconData? trailingIcon;
          Color? iconColor;

          if (isAnswered) {
            if (isCorrect) {
              borderColor = Colors.green;
              trailingIcon = Icons.check_circle_rounded;
              iconColor = Colors.green;
            } else if (isSelected) {
              borderColor = Colors.redAccent;
              trailingIcon = Icons.cancel_rounded;
              iconColor = Colors.redAccent;
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FlashaCard(
              onTap: isAnswered ? null : () => onSelectOption(index),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Container(
                decoration: borderColor != null
                    ? BoxDecoration(
                        border: Border(
                          left: BorderSide(color: borderColor, width: 4),
                        ),
                      )
                    : null,
                padding: borderColor != null
                    ? const EdgeInsets.only(left: 10)
                    : EdgeInsets.zero,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        question.options[index],
                        style: textTheme.titleMedium,
                      ),
                    ),
                    if (trailingIcon != null)
                      Icon(trailingIcon, color: iconColor),
                  ],
                ),
              ),
            ),
          );
        }),
        if (quizState.isAnswered) ...[
          const SizedBox(height: 8),
          AnimatedEntry(
            child: FlashaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quizState.selectedOptionIndex == question.correctIndex
                        ? 'Correct!'
                        : 'Not quite!',
                    style: textTheme.titleMedium?.copyWith(
                      color: quizState.selectedOptionIndex ==
                              question.correctIndex
                          ? Colors.green
                          : Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(question.explanation, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onNext,
            child: Text(
              current == total ? 'View Results' : 'Next Question',
            ),
          ),
        ],
      ],
    );
  }
}

class _QuizResultsView extends StatelessWidget {
  const _QuizResultsView({
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percentage = ((score / total) * 100).round();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AnimatedEntry(
          child: FlashaCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 20),
                Text('Quiz Complete!', style: textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'You scored $score out of $total ($percentage%)',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onRestart,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Restart Quiz'),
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
