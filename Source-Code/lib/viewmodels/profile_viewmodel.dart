import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../viewmodels/auth_viewmodel.dart';

class UserProfileData {
  const UserProfileData({
    required this.username,
    required this.email,
    required this.learningLevel,
    required this.dailyGoal,
    required this.isGuest,
  });

  final String username;
  final String email;
  final String learningLevel;
  final int dailyGoal;
  final bool isGuest;

  UserProfileData copyWith({
    String? username,
    String? email,
    String? learningLevel,
    int? dailyGoal,
    bool? isGuest,
  }) {
    return UserProfileData(
      username: username ?? this.username,
      email: email ?? this.email,
      learningLevel: learningLevel ?? this.learningLevel,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}

final profileViewModelProvider =
    StateNotifierProvider<ProfileViewModel, UserProfileData>((ref) {
  final authUser = ref.watch(authViewModelProvider).valueOrNull;
  final localStorage = ref.watch(localStorageServiceProvider);

  final savedName = localStorage.getString('profile_username');
  final savedLevel = localStorage.getString('profile_level') ?? 'Beginner';
  final savedGoal = localStorage.getInt('profile_daily_goal') ?? 10;

  final isGuest = authUser == null || authUser.uid == 'guest';
  final defaultName = authUser?.displayName?.isNotEmpty == true
      ? authUser!.displayName!
      : (authUser?.email?.split('@').first ?? 'Guest Learner');
  final email = isGuest ? 'Offline Guest Profile' : (authUser.email ?? '');

  return ProfileViewModel(
    localStorage,
    UserProfileData(
      username: savedName?.isNotEmpty == true ? savedName! : defaultName,
      email: email,
      learningLevel: savedLevel,
      dailyGoal: savedGoal,
      isGuest: isGuest,
    ),
  );
});

class ProfileViewModel extends StateNotifier<UserProfileData> {
  ProfileViewModel(this._localStorage, super.initialState);

  final LocalStorageService _localStorage;

  Future<void> updateProfile({
    required String username,
    required String learningLevel,
    required int dailyGoal,
  }) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return;

    state = state.copyWith(
      username: trimmed,
      learningLevel: learningLevel,
      dailyGoal: dailyGoal,
    );

    await _localStorage.setString('profile_username', trimmed);
    await _localStorage.setString('profile_level', learningLevel);
    await _localStorage.setInt('profile_daily_goal', dailyGoal);
  }
}
