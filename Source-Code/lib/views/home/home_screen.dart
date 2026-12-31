import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/responsive_layout.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/quick_shortcuts_row.dart';
import 'widgets/stats_and_goal_section.dart';
import 'widgets/word_of_the_day_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Business',
    'Travel',
    'Academic',
    'Daily',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature is ready to open from here.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authViewModelProvider).valueOrNull;
    final flashcardsState = ref.watch(homeViewModelProvider);
    final cards = flashcardsState.valueOrNull ?? [];
    final textTheme = Theme.of(context).textTheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Text('FLASHA'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => context.push('/settings'),
              tooltip: 'Settings',
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 960 : 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(child: DashboardHeader(user: user)),
                const SizedBox(height: 20),
                AnimatedEntry(
                  delayMs: 50,
                  child: TextField(
                    controller: _searchController,
                    onSubmitted: (query) {
                      if (query.trim().isNotEmpty) {
                        _showComingSoon('Dictionary search for "$query"');
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search dictionary...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const AnimatedEntry(
                  delayMs: 100,
                  child: WordOfTheDayCard(),
                ),
                const SizedBox(height: 20),
                AnimatedEntry(
                  delayMs: 150,
                  child: QuickShortcutsRow(
                    onFlashcardsTap: () => context.go('/flashcards'),
                    onDictionaryTap: () => context.go('/dictionary'),
                    onQuizTap: () => context.go('/practice'),
                  ),
                ),
                const SizedBox(height: 20),
                AnimatedEntry(
                  delayMs: 200,
                  child: StatsAndGoalSection(wordsCount: cards.length),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Categories', style: textTheme.titleLarge),
                    TextButton(
                      onPressed: () => context.push('/categories'),
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      return ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text('Continue Learning', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                if (flashcardsState.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (cards.isEmpty)
                  FlashaCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color:
                                AppTheme.primaryPurple.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            color: AppTheme.primaryPurple,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No active decks yet',
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                'Start with Flashcards or Dictionary to build your deck.',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...cards.take(3).map(
                        (card) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: FlashaCard(
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.accentGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.style_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(card.title, style: textTheme.titleMedium),
                              subtitle: Text(
                                card.front,
                                style: textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 24),
                Text('Daily Challenge', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                FlashaCard(
                  onTap: () => _showComingSoon('Daily Challenge'),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '5-Minute Quick Quiz',
                              style: textTheme.titleMedium,
                            ),
                            Text(
                              'Test today\'s vocabulary and boost your streak.',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
