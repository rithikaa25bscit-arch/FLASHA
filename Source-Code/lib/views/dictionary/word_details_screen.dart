import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../models/word_model.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class WordDetailsScreen extends ConsumerWidget {
  const WordDetailsScreen({
    super.key,
    required this.word,
  });

  final WordModel word;

  Future<void> _speak(
    BuildContext context,
    WidgetRef ref,
    String text,
  ) async {
    final error = await ref.read(ttsServiceProvider).speak(text);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final favorites = ref.watch(favoritesViewModelProvider);
    final isFavorite = favorites.contains(word.word);
    final speechRate = ref.watch(
      settingsViewModelProvider.select((s) => s.speechRate),
    );

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(word.word),
          actions: [
            IconButton(
              icon: const Icon(Icons.stop_circle_outlined),
              tooltip: 'Stop Pronunciation',
              onPressed: () => ref.read(ttsServiceProvider).stop(),
            ),
            IconButton(
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite ? Colors.pinkAccent : null,
              ),
              tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
              onPressed: () => ref
                  .read(favoritesViewModelProvider.notifier)
                  .toggleFavorite(word.word),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(
                  child: FlashaCard(
                    gradient: AppTheme.accentGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                word.word,
                                style: textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: 32,
                                ),
                              ),
                            ),
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.2),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                              tooltip: 'Pronounce Word',
                              onPressed: () => _speak(context, ref, word.word),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${word.phonetic}  •  ${word.partOfSpeech}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontStyle: FontStyle.italic,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [0.35, 0.45, 0.6].map((rate) {
                            final selected = (speechRate - rate).abs() < 0.05;
                            return ChoiceChip(
                              label: Text('${rate}x'),
                              selected: selected,
                              onSelected: (_) => ref
                                  .read(settingsViewModelProvider.notifier)
                                  .setSpeechRate(rate),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedEntry(
                  delayMs: 60,
                  child: FlashaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Meaning & Definition',
                              style: textTheme.titleMedium,
                            ),
                            IconButton(
                              icon: const Icon(Icons.volume_up_outlined),
                              tooltip: 'Pronounce Definition',
                              onPressed: () =>
                                  _speak(context, ref, word.definition),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(word.definition, style: textTheme.bodyMedium),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Example', style: textTheme.titleMedium),
                            IconButton(
                              icon: const Icon(Icons.volume_up_outlined),
                              tooltip: 'Pronounce Example',
                              onPressed: () =>
                                  _speak(context, ref, word.example),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '"${word.example}"',
                          style: textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (word.synonyms.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  AnimatedEntry(
                    delayMs: 120,
                    child: FlashaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Synonyms', style: textTheme.titleMedium),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: word.synonyms
                                .map((s) => Chip(label: Text(s)))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (word.antonyms.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  AnimatedEntry(
                    delayMs: 180,
                    child: FlashaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Antonyms', style: textTheme.titleMedium),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: word.antonyms
                                .map((a) => Chip(label: Text(a)))
                                .toList(),
                          ),
                        ],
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
