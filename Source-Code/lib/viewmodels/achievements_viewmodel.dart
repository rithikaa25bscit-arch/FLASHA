import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/daily_challenge_viewmodel.dart';
import '../viewmodels/favorites_viewmodel.dart';

class AchievementBadge {
  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool isUnlocked;
}

class AchievementsData {
  const AchievementsData({
    required this.learningPoints,
    required this.streakDays,
    required this.dailyGoalProgress,
    required this.weeklyGoalProgress,
    required this.badges,
  });

  final int learningPoints;
  final int streakDays;
  final double dailyGoalProgress;
  final double weeklyGoalProgress;
  final List<AchievementBadge> badges;
}

final achievementsProvider = Provider<AchievementsData>((ref) {
  final learnedCount = ref.watch(categoryViewModelProvider).learnedWords.length;
  final dailyState = ref.watch(dailyChallengeViewModelProvider);
  final favoritesCount = ref.watch(favoritesViewModelProvider).length;

  final quizAttempts = dailyState.history.length;
  final streakDays = dailyState.history.length;
  final points =
      (learnedCount * 10) + (quizAttempts * 25) + (favoritesCount * 5);

  final dailyGoalProgress = (learnedCount / 10).clamp(0.0, 1.0);
  final weeklyGoalProgress = (learnedCount / 50).clamp(0.0, 1.0);

  final badges = [
    AchievementBadge(
      id: 'first_word',
      title: 'First Word',
      description: 'Learn your first vocabulary word.',
      icon: Icons.looks_one_rounded,
      isUnlocked: learnedCount >= 1,
    ),
    AchievementBadge(
      id: 'first_quiz',
      title: 'First Quiz',
      description: 'Complete your first daily quiz.',
      icon: Icons.quiz_rounded,
      isUnlocked: quizAttempts >= 1,
    ),
    AchievementBadge(
      id: 'ten_words',
      title: '10 Words',
      description: 'Master 10 vocabulary words.',
      icon: Icons.star_rounded,
      isUnlocked: learnedCount >= 10,
    ),
    AchievementBadge(
      id: 'fifty_words',
      title: '50 Words',
      description: 'Master 50 vocabulary words.',
      icon: Icons.workspace_premium_rounded,
      isUnlocked: learnedCount >= 50,
    ),
    AchievementBadge(
      id: 'hundred_words',
      title: '100 Words',
      description: 'Master 100 vocabulary words.',
      icon: Icons.military_tech_rounded,
      isUnlocked: learnedCount >= 100,
    ),
    AchievementBadge(
      id: 'seven_day_streak',
      title: '7-Day Streak',
      description: 'Maintain a 7-day learning streak.',
      icon: Icons.local_fire_department_rounded,
      isUnlocked: streakDays >= 7,
    ),
  ];

  return AchievementsData(
    learningPoints: points,
    streakDays: streakDays,
    dailyGoalProgress: dailyGoalProgress,
    weeklyGoalProgress: weeklyGoalProgress,
    badges: badges,
  );
});
