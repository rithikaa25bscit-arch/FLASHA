import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../core/services/notification_service.dart';
import '../repositories/dictionary_repository.dart';

class SettingsState {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.textScale = 1.0,
    this.speechRate = 0.45,
    this.dailyGoal = 10,
    this.notificationsEnabled = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
  });

  final ThemeMode themeMode;
  final double textScale;
  final double speechRate;
  final int dailyGoal;
  final bool notificationsEnabled;
  final int reminderHour;
  final int reminderMinute;

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? textScale,
    double? speechRate,
    int? dailyGoal,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      speechRate: speechRate ?? this.speechRate,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, SettingsState>((ref) {
  return SettingsViewModel(
    ref.watch(localStorageServiceProvider),
    ref.watch(dictionaryRepositoryProvider),
    ref.watch(notificationServiceProvider),
  );
});

class SettingsViewModel extends StateNotifier<SettingsState> {
  SettingsViewModel(
    this._localStorage,
    this._dictionaryRepository,
    this._notificationService,
  ) : super(_loadInitial(_localStorage));

  final LocalStorageService _localStorage;
  final DictionaryRepository _dictionaryRepository;
  final NotificationService _notificationService;

  static const String _textScaleKey = 'settings_text_scale';
  static const String _speechRateKey = 'settings_speech_rate';
  static const String _notificationsKey = 'settings_notifications';
  static const String _reminderHourKey = 'settings_reminder_hour';
  static const String _reminderMinuteKey = 'settings_reminder_minute';

  static SettingsState _loadInitial(LocalStorageService storage) {
    final modeStr = storage.getThemeMode();
    final themeMode = switch (modeStr) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return SettingsState(
      themeMode: themeMode,
      textScale: (storage.getInt(_textScaleKey) ?? 100) / 100.0,
      speechRate: (storage.getInt(_speechRateKey) ?? 45) / 100.0,
      dailyGoal: storage.getInt('profile_daily_goal') ?? 10,
      notificationsEnabled: (storage.getInt(_notificationsKey) ?? 1) == 1,
      reminderHour: storage.getInt(_reminderHourKey) ?? 9,
      reminderMinute: storage.getInt(_reminderMinuteKey) ?? 0,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _localStorage.setThemeMode(mode.name);
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    await _localStorage.setInt(_textScaleKey, (scale * 100).round());
  }

  Future<void> setSpeechRate(double rate) async {
    state = state.copyWith(speechRate: rate);
    await _localStorage.setInt(_speechRateKey, (rate * 100).round());
  }

  Future<void> setDailyGoal(int goal) async {
    state = state.copyWith(dailyGoal: goal);
    await _localStorage.setInt('profile_daily_goal', goal);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _localStorage.setInt(_notificationsKey, enabled ? 1 : 0);
    if (enabled) {
      await _notificationService.scheduleDailyReminder(state.reminderTime);
    } else {
      await _notificationService.cancelDailyReminder();
    }
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    state = state.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    await _localStorage.setInt(_reminderHourKey, time.hour);
    await _localStorage.setInt(_reminderMinuteKey, time.minute);
    if (state.notificationsEnabled) {
      await _notificationService.scheduleDailyReminder(time);
    }
  }

  Future<void> clearSearchHistory() async {
    await _dictionaryRepository.clearSearchHistory();
  }

  Future<void> resetProgress() async {
    await _localStorage.setStringList('learned_category_words', const []);
    await _localStorage.setStringList('daily_challenge_history', const []);
    await _localStorage.setStringList('completed_sentences', const []);
    await _localStorage.setInt('flashcards_session_index', 0);
  }
}
