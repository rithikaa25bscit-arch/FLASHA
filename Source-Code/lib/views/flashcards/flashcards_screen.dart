import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/word_model.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/flashcards_session_viewmodel.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(flashcardsSessionProvider);
    final notifier = ref.read(flashcardsSessionProvider.notifier);
    final learnedWords = ref.watch(categoryViewModelProvider).learnedWords;
    final favorites = ref.watch(favoritesViewModelProvider);
    final word = session.currentWord;
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Flashcards'),
          actions: [
            IconButton(
              icon: const Icon(Icons.shuffle_rounded),
              tooltip: 'Shuffle Deck',
              onPressed: notifier.shuffleDeck,
            ),
          ],
        ),
        body: word == null
            ? const Center(child: Text('No flashcards available.'))
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Card ${session.currentIndex + 1} of ${session.deck.length}',
                              style: textTheme.titleMedium,
                            ),
                            Text(
                              '${learnedWords.length} learned',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppTheme.primaryPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: (session.currentIndex + 1) /
                                session.deck.length,
                            minHeight: 8,
                            backgroundColor:
                                AppTheme.primaryPurple.withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryPurple,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: GestureDetector(
                            onTap: notifier.toggleFlip,
                            child: _FlipCard(
                              word: word,
                              isFlipped: session.isFlipped,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton.filledTonal(
                              icon: Icon(
                                favorites.contains(word.word)
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: favorites.contains(word.word)
                                    ? Colors.pinkAccent
                                    : null,
                              ),
                              tooltip: 'Favorite',
                              onPressed: () => ref
                                  .read(favoritesViewModelProvider.notifier)
                                  .toggleFavorite(word.word),
                            ),
                            const SizedBox(width: 16),
                            FilledButton.tonalIcon(
                              onPressed: () => ref
                                  .read(categoryViewModelProvider.notifier)
                                  .toggleWordLearned(word.word),
                              icon: Icon(
                                learnedWords.contains(word.word)
                                    ? Icons.check_circle_rounded
                                    : Icons.check_circle_outline_rounded,
                              ),
                              label: Text(
                                learnedWords.contains(word.word)
                                    ? 'Learned'
                                    : 'Mark Learned',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: notifier.previousCard,
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: const Text('Previous'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: notifier.nextCard,
                                icon: const Icon(Icons.arrow_forward_rounded),
                                label: const Text('Next'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.word,
    required this.isFlipped,
  });

  final WordModel word;
  final bool isFlipped;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: isFlipped ? 1.0 : 0.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
      builder: (context, value, _) {
        final angle = value * math.pi;
        final showBack = value >= 0.5;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: showBack
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(math.pi),
                  child: _CardBack(word: word),
                )
              : _CardFront(word: word),
        );
      },
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.word});

  final WordModel word;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FlashaCard(
      gradient: AppTheme.accentGradient,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              word.word,
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontSize: 34,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${word.phonetic} • ${word.partOfSpeech}',
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Tap card to flip',
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.word});

  final WordModel word;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FlashaCard(
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Definition', style: textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(word.definition, style: textTheme.bodyMedium),
              const SizedBox(height: 16),
              Text('Example', style: textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                '"${word.example}"',
                style: textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
              if (word.synonyms.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Synonyms', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: word.synonyms
                      .map((s) => Chip(label: Text(s)))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
