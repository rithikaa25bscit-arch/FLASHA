import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../models/category_model.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class CategoryWordsScreen extends ConsumerWidget {
  const CategoryWordsScreen({
    super.key,
    required this.category,
  });

  final CategoryModel category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(categoryViewModelProvider);
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(category.name)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: category.words.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final word = category.words[index];
                final isLearned = state.learnedWords.contains(word.word);

                return AnimatedEntry(
                  delayMs: index * 40,
                  child: FlashaCard(
                    onTap: () => context.push('/word-details', extra: word),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(word.word, style: textTheme.titleMedium),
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
                        IconButton(
                          icon: Icon(
                            isLearned
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                            color: isLearned ? AppTheme.primaryPurple : null,
                          ),
                          tooltip: isLearned
                              ? 'Marked as learned'
                              : 'Mark as learned',
                          onPressed: () => ref
                              .read(categoryViewModelProvider.notifier)
                              .toggleWordLearned(word.word),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
