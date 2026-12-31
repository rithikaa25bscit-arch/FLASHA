import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../viewmodels/settings_viewmodel.dart';

final ttsServiceProvider = Provider<TtsService>((ref) {
  final speechRate = ref.watch(
    settingsViewModelProvider.select((s) => s.speechRate),
  );
  final service = TtsService(initialRate: speechRate);
  ref.onDispose(service.stop);
  return service;
});

class TtsService {
  TtsService({double initialRate = 0.45}) : _rate = initialRate {
    _configure();
  }

  final FlutterTts _tts = FlutterTts();
  double _rate;

  Future<void> _configure() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(_rate);
      await _tts.setPitch(1.0);
    } catch (_) {
      // Handled gracefully when speak() is invoked.
    }
  }

  Future<String?> speak(String text, {double? rate}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return 'Nothing to pronounce.';
    }

    try {
      final available = await _tts.isLanguageAvailable('en-US');
      if (available == false) {
        return 'English voice data is unavailable on this device.';
      }
      if (rate != null) {
        _rate = rate;
      }
      await _tts.setSpeechRate(_rate);
      await _tts.stop();
      final result = await _tts.speak(trimmed);
      if (result == 0) {
        return 'Unable to start pronunciation.';
      }
      return null;
    } on PlatformException catch (e) {
      return e.message ?? 'Pronunciation error occurred.';
    } catch (_) {
      return 'Pronunciation is unavailable on this device.';
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore stop errors during disposal.
    }
  }
}
