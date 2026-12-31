import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main.dart');
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return LocalStorageService(prefs);
});

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _themeModeKey = 'theme_mode';
  static const String _onboardingCompleteKey = 'onboarding_complete';
  static const String _guestModeKey = 'guest_mode';

  String? getThemeMode() => _prefs.getString(_themeModeKey);

  Future<bool> setThemeMode(String mode) => _prefs.setString(_themeModeKey, mode);

  bool isOnboardingComplete() => _prefs.getBool(_onboardingCompleteKey) ?? false;

  Future<bool> setOnboardingComplete(bool value) =>
      _prefs.setBool(_onboardingCompleteKey, value);

  bool isGuestMode() => _prefs.getBool(_guestModeKey) ?? false;

  Future<bool> setGuestMode(bool value) => _prefs.setBool(_guestModeKey, value);

  List<String> getStringList(String key) => _prefs.getStringList(key) ?? [];

  Future<bool> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  int? getInt(String key) => _prefs.getInt(key);

  Future<bool> setInt(String key, int value) => _prefs.setInt(key, value);

  String? getString(String key) => _prefs.getString(key);

  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);
}
