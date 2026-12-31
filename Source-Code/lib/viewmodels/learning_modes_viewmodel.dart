import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../models/word_model.dart';
import '../repositories/dictionary_repository.dart';

enum LearningDifficulty { all, beginner, intermediate, advanced }

enum LearningModeType {
  beginner,
  intermediate,
  advanced,
  dailyVocabulary,
  revision,
  randomWord,
}

class LearningModeInfo {
  const LearningModeInfo({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.difficulty,
    required this.words,
  });

  final LearningModeType type;
  final String title;
  final String subtitle;
  final LearningDifficulty difficulty;
  final List<WordModel> words;

  int get wordCount => words.length;
}

class LearningModesState {
  const LearningModesState({
    this.selectedDifficulty = LearningDifficulty.all,
    this.selectedMode,
    this.modes = const [],
    this.progressByMode = const {},
  });

  final LearningDifficulty selectedDifficulty;
  final LearningModeType? selectedMode;
  final List<LearningModeInfo> modes;
  final Map<LearningModeType, int> progressByMode;

  List<LearningModeInfo> get filteredModes {
    if (selectedDifficulty == LearningDifficulty.all) return modes;
    return modes.where((m) => m.difficulty == selectedDifficulty).toList();
  }

  LearningModesState copyWith({
    LearningDifficulty? selectedDifficulty,
    LearningModeType? selectedMode,
    List<LearningModeInfo>? modes,
    Map<LearningModeType, int>? progressByMode,
  }) {
    return LearningModesState(
      selectedDifficulty: selectedDifficulty ?? this.selectedDifficulty,
      selectedMode: selectedMode ?? this.selectedMode,
      modes: modes ?? this.modes,
      progressByMode: progressByMode ?? this.progressByMode,
    );
  }
}

final learningModesViewModelProvider =
    StateNotifierProvider<LearningModesViewModel, LearningModesState>((ref) {
  return LearningModesViewModel(
    ref.watch(dictionaryRepositoryProvider),
    ref.watch(localStorageServiceProvider),
  );
});

class LearningModesViewModel extends StateNotifier<LearningModesState> {
  LearningModesViewModel(this._dictionaryRepo, this._localStorage)
      : super(const LearningModesState()) {
    _init();
  }

  final DictionaryRepository _dictionaryRepo;
  final LocalStorageService _localStorage;

  void _init() {
    final allWords = _dictionaryRepo.getAllWordsAlphabetical();
    final third = (allWords.length / 3).ceil().clamp(1, allWords.length);

    final beginnerWords = allWords.take(third).toList();
    final intermediateWords = allWords.skip(third).take(third).toList();
    final advancedWords = allWords.skip(third * 2).toList();
    final randomWords = List<WordModel>.from(allWords)..shuffle(Random());

    final modes = [
      LearningModeInfo(
        type: LearningModeType.beginner,
        title: 'Beginner',
        subtitle: 'Core everyday vocabulary',
        difficulty: LearningDifficulty.beginner,
        words: beginnerWords,
      ),
      LearningModeInfo(
        type: LearningModeType.intermediate,
        title: 'Intermediate',
        subtitle: 'Fluent conversation & work',
        difficulty: LearningDifficulty.intermediate,
        words: intermediateWords.isEmpty ? allWords : intermediateWords,
      ),
      LearningModeInfo(
        type: LearningModeType.advanced,
        title: 'Advanced',
        subtitle: 'Expressive & nuanced words',
        difficulty: LearningDifficulty.advanced,
        words: advancedWords.isEmpty ? allWords : advancedWords,
      ),
      LearningModeInfo(
        type: LearningModeType.dailyVocabulary,
        title: 'Daily Vocabulary',
        subtitle: 'Curated words for today',
        difficulty: LearningDifficulty.beginner,
        words: allWords.take(5).toList(),
      ),
      LearningModeInfo(
        type: LearningModeType.revision,
        title: 'Revision',
        subtitle: 'Review previously seen words',
        difficulty: LearningDifficulty.intermediate,
        words: allWords,
      ),
      LearningModeInfo(
        type: LearningModeType.randomWord,
        title: 'Random Word',
        subtitle: 'Surprise mix from your deck',
        difficulty: LearningDifficulty.advanced,
        words: randomWords,
      ),
    ];

    final progress = <LearningModeType, int>{};
    for (final mode in LearningModeType.values) {
      progress[mode] = _localStorage.getInt(_progressKey(mode)) ?? 0;
    }

    state = state.copyWith(modes: modes, progressByMode: progress);
  }

  static String _progressKey(LearningModeType mode) =>
      'learning_mode_progress_${mode.name}';

  void setDifficultyFilter(LearningDifficulty difficulty) {
    state = state.copyWith(selectedDifficulty: difficulty);
  }

  Future<void> selectMode(LearningModeType mode) async {
    state = state.copyWith(selectedMode: mode);
  }

  Future<void> saveModeProgress(LearningModeType mode, int completed) async {
    final updated = Map<LearningModeType, int>.from(state.progressByMode);
    updated[mode] = completed;
    state = state.copyWith(progressByMode: updated);
    await _localStorage.setInt(_progressKey(mode), completed);
  }
}
