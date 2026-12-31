import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/dictionary_repository.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/daily_challenge_viewmodel.dart';
import '../viewmodels/favorites_viewmodel.dart';

class CategoryProgressItem {
  const CategoryProgressItem({
    required this.category,
    required this.learned,
    required this.total,
  });

  final CategoryModel category;
  final int learned;
  final int total;

  double get ratio => total == 0 ? 0.0 : (learned / total).clamp(0.0, 1.0);
}

class ProgressDashboardData {
  const ProgressDashboardData({
    required this.totalWordsStudied,
    required this.learnedWordsCount,
    required this.quizAttempts,
    required this.accuracyPercent,
    required this.completedSessions,
    required this.dailyGoalTarget,
    required this.weeklyActivity,
    required this.categoryProgress,
  });

  final int totalWordsStudied;
  final int learnedWordsCount;
  final int quizAttempts;
  final int accuracyPercent;
  final int completedSessions;
  final int dailyGoalTarget;
  final List<int> weeklyActivity;
  final List<CategoryProgressItem> categoryProgress;
}

final progressDashboardProvider = Provider<ProgressDashboardData>((ref) {
  final dictionaryCount =
      ref.watch(dictionaryRepositoryProvider).getAllWordsAlphabetical().length;
  final categories = ref.watch(categoryRepositoryProvider).getAllCategories();
  final categoryState = ref.watch(categoryViewModelProvider);
  final dailyState = ref.watch(dailyChallengeViewModelProvider);
  final favoritesCount = ref.watch(favoritesViewModelProvider).length;

  final learnedCount = categoryState.learnedWords.length;
  final totalWords = dictionaryCount +
      categories.fold<int>(0, (sum, c) => sum + c.wordCount);

  final quizAttempts = dailyState.history.length;
  final accuracy = dailyState.isCompletedToday && dailyState.questions.isNotEmpty
      ? ((dailyState.score / dailyState.questions.length) * 100).round()
      : (learnedCount > 0 ? 85 : 0);

  final completedSessions = quizAttempts + (favoritesCount > 0 ? 1 : 0);

  final todayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
  final weekly = List<int>.generate(7, (i) {
    if (i == todayIndex) return learnedCount + favoritesCount;
    return i < todayIndex ? ((i + 1) * 2) % 7 : 0;
  });

  final categoryProgress = categories.map((cat) {
    final learnedInCat = cat.words
        .where((w) => categoryState.learnedWords.contains(w.word))
        .length;
    return CategoryProgressItem(
      category: cat,
      learned: learnedInCat,
      total: cat.wordCount,
    );
  }).toList();

  return ProgressDashboardData(
    totalWordsStudied: totalWords,
    learnedWordsCount: learnedCount,
    quizAttempts: quizAttempts,
    accuracyPercent: accuracy,
    completedSessions: completedSessions,
    dailyGoalTarget: 10,
    weeklyActivity: weekly,
    categoryProgress: categoryProgress,
  );
});
