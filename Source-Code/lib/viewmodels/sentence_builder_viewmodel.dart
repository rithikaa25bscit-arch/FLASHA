import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../models/word_model.dart';
import '../repositories/dictionary_repository.dart';

class SentenceBuilderState {
  const SentenceBuilderState({
    required this.words,
    this.currentIndex = 0,
    this.completedSentences = const [],
    this.feedbackMessage,
    this.isSuccess = false,
  });

  final List<WordModel> words;
  final int currentIndex;
  final List<String> completedSentences;
  final String? feedbackMessage;
  final bool isSuccess;

  WordModel get currentWord => words[currentIndex];

  SentenceBuilderState copyWith({
    List<WordModel>? words,
    int? currentIndex,
    List<String>? completedSentences,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? isSuccess,
  }) {
    return SentenceBuilderState(
      words: words ?? this.words,
      currentIndex: currentIndex ?? this.currentIndex,
      completedSentences: completedSentences ?? this.completedSentences,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

final sentenceBuilderViewModelProvider =
    StateNotifierProvider<SentenceBuilderViewModel, SentenceBuilderState>((ref) {
  return SentenceBuilderViewModel(
    ref.watch(dictionaryRepositoryProvider),
    ref.watch(localStorageServiceProvider),
  );
});

class SentenceBuilderViewModel extends StateNotifier<SentenceBuilderState> {
  SentenceBuilderViewModel(this._dictionaryRepo, this._localStorage)
      : super(
          SentenceBuilderState(
            words: _dictionaryRepo.getAllWordsAlphabetical(),
            completedSentences: _localStorage.getStringList(_completedKey),
          ),
        );

  final DictionaryRepository _dictionaryRepo;
  final LocalStorageService _localStorage;
  static const String _completedKey = 'completed_sentences';

  Future<void> submitSentence(String input) async {
    final trimmed = input.trim();
    final target = state.currentWord.word;

    if (trimmed.isEmpty) {
      state = state.copyWith(
        feedbackMessage: 'Please write a sentence before submitting.',
        isSuccess: false,
      );
      return;
    }

    if (!trimmed.toLowerCase().contains(target.toLowerCase())) {
      state = state.copyWith(
        feedbackMessage: 'Try including the word "$target" in your sentence.',
        isSuccess: false,
      );
      return;
    }

    if (trimmed.split(RegExp(r'\s+')).length < 4) {
      state = state.copyWith(
        feedbackMessage: 'Write a complete sentence (at least 4 words).',
        isSuccess: false,
      );
      return;
    }

    final entry = '$target: $trimmed';
    final updated = [entry, ...state.completedSentences];
    state = state.copyWith(
      completedSentences: updated,
      feedbackMessage: 'Great job! Your sentence has been saved.',
      isSuccess: true,
    );
    await _localStorage.setStringList(_completedKey, updated);
  }

  void resetFeedback() {
    state = state.copyWith(clearFeedback: true, isSuccess: false);
  }

  void nextWord() {
    final next = (state.currentIndex + 1) % state.words.length;
    state = state.copyWith(
      currentIndex: next,
      clearFeedback: true,
      isSuccess: false,
    );
  }
}
