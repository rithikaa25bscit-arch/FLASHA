import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/sentence_builder_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class SentenceBuilderScreen extends ConsumerStatefulWidget {
  const SentenceBuilderScreen({super.key});

  @override
  ConsumerState<SentenceBuilderScreen> createState() =>
      _SentenceBuilderScreenState();
}

class _SentenceBuilderScreenState
    extends ConsumerState<SentenceBuilderScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _reset() {
    _controller.clear();
    ref.read(sentenceBuilderViewModelProvider.notifier).resetFeedback();
  }

  void _nextWord() {
    _controller.clear();
    ref.read(sentenceBuilderViewModelProvider.notifier).nextWord();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sentenceBuilderViewModelProvider);
    final notifier = ref.read(sentenceBuilderViewModelProvider.notifier);
    final word = state.currentWord;
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Sentence Builder')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(
                  key: ValueKey(word.word),
                  child: FlashaCard(
                    gradient: AppTheme.accentGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          word.word,
                          style: textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          word.definition,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.95),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Example: "${word.example}"',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _controller,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write a sentence using "${word.word}"...',
                  ),
                ),
                if (state.feedbackMessage != null) ...[
                  const SizedBox(height: 12),
                  FlashaCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          state.isSuccess
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          color: state.isSuccess
                              ? Colors.green
                              : Colors.orangeAccent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.feedbackMessage!,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () =>
                            notifier.submitSentence(_controller.text),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Submit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: _nextWord,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Next Word'),
                ),
                if (state.completedSentences.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text('Saved Sentences', style: textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ...state.completedSentences.take(5).map(
                        (sentence) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: FlashaCard(
                            padding: const EdgeInsets.all(14),
                            child: Text(sentence, style: textTheme.bodyMedium),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
