import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../models/word_model.dart';
import '../../viewmodels/dictionary_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectWord(WordModel word) {
    ref.read(dictionaryViewModelProvider.notifier).recordSelection(word.word);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _WordDetailSheet(word: word),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dictionaryViewModelProvider);
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Dictionary')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => ref
                        .read(dictionaryViewModelProvider.notifier)
                        .updateQuery(value),
                    decoration: InputDecoration(
                      hintText: 'Search words...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: state.query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(dictionaryViewModelProvider.notifier)
                                    .clearQuery();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                if (state.suggestions.isNotEmpty)
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.suggestions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final suggestion = state.suggestions[index];
                        return ActionChip(
                          label: Text(suggestion),
                          onPressed: () {
                            _searchController.text = suggestion;
                            ref
                                .read(dictionaryViewModelProvider.notifier)
                                .updateQuery(suggestion);
                          },
                        );
                      },
                    ),
                  ),
                if (state.query.isEmpty && state.history.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Recent Searches', style: textTheme.titleMedium),
                            TextButton(
                              onPressed: () => ref
                                  .read(dictionaryViewModelProvider.notifier)
                                  .clearHistory(),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          children: state.history
                              .map(
                                (item) => ActionChip(
                                  avatar: const Icon(
                                    Icons.history_rounded,
                                    size: 16,
                                  ),
                                  label: Text(item),
                                  onPressed: () {
                                    _searchController.text = item;
                                    ref
                                        .read(
                                          dictionaryViewModelProvider.notifier,
                                        )
                                        .updateQuery(item);
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: state.results.isEmpty
                      ? Center(
                          child: Text(
                            'No matching words found.',
                            style: textTheme.bodyMedium,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: state.results.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final word = state.results[index];
                            return AnimatedEntry(
                              delayMs: (index * 30).clamp(0, 240),
                              child: FlashaCard(
                                onTap: () => _selectWord(word),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.accentGradient,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.menu_book_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                word.word,
                                                style: textTheme.titleMedium,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                word.partOfSpeech,
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                  fontStyle: FontStyle.italic,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            word.definition,
                                            style: textTheme.bodyMedium,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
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

class _WordDetailSheet extends StatelessWidget {
  const _WordDetailSheet({required this.word});

  final WordModel word;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(word.word, style: textTheme.headlineMedium),
              ),
              Chip(label: Text(word.partOfSpeech)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            word.phonetic,
            style: textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          Text('Definition', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(word.definition, style: textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text('Example', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            '"${word.example}"',
            style: textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
          ),
          if (word.synonyms.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Synonyms', style: textTheme.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: word.synonyms.map((s) => Chip(label: Text(s))).toList(),
            ),
          ],
          if (word.antonyms.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Antonyms', style: textTheme.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: word.antonyms.map((a) => Chip(label: Text(a))).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
