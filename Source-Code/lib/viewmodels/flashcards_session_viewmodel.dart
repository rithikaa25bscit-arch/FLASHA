import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../models/word_model.dart';
import '../repositories/dictionary_repository.dart';

class FlashcardsSessionState {
  const FlashcardsSessionState({
    required this.deck,
    this.currentIndex = 0,
    this.isFlipped = false,
  });

  final List<WordModel> deck;
  final int currentIndex;
  final bool isFlipped;

  WordModel? get currentWord =>
      deck.isEmpty ? null : deck[currentIndex.clamp(0, deck.length - 1)];

  FlashcardsSessionState copyWith({
    List<WordModel>? deck,
    int? currentIndex,
    bool? isFlipped,
  }) {
    return FlashcardsSessionState(
      deck: deck ?? this.deck,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
    );
  }
}

final flashcardsSessionProvider = StateNotifierProvider<
    FlashcardsSessionViewModel, FlashcardsSessionState>((ref) {
  return FlashcardsSessionViewModel(
    ref.watch(dictionaryRepositoryProvider),
    ref.watch(localStorageServiceProvider),
  );
});

class FlashcardsSessionViewModel
    extends StateNotifier<FlashcardsSessionState> {
  FlashcardsSessionViewModel(this._dictionaryRepo, this._localStorage)
      : super(
          FlashcardsSessionState(
            deck: _dictionaryRepo.getAllWordsAlphabetical(),
            currentIndex: _restoreIndex(
              _localStorage,
              _dictionaryRepo.getAllWordsAlphabetical().length,
            ),
          ),
        );

  final DictionaryRepository _dictionaryRepo;
  final LocalStorageService _localStorage;
  static const String _sessionIndexKey = 'flashcards_session_index';

  static int _restoreIndex(LocalStorageService storage, int length) {
    if (length == 0) return 0;
    final saved = storage.getInt(_sessionIndexKey) ?? 0;
    return saved.clamp(0, length - 1);
  }

  void toggleFlip() {
    state = state.copyWith(isFlipped: !state.isFlipped);
  }

  Future<void> nextCard() async {
    if (state.deck.isEmpty) return;
    final next = (state.currentIndex + 1) % state.deck.length;
    state = state.copyWith(currentIndex: next, isFlipped: false);
    await _localStorage.setInt(_sessionIndexKey, next);
  }

  Future<void> previousCard() async {
    if (state.deck.isEmpty) return;
    final prev =
        (state.currentIndex - 1 + state.deck.length) % state.deck.length;
    state = state.copyWith(currentIndex: prev, isFlipped: false);
    await _localStorage.setInt(_sessionIndexKey, prev);
  }

  Future<void> shuffleDeck() async {
    final shuffled = List<WordModel>.from(state.deck)..shuffle(Random());
    state = FlashcardsSessionState(
      deck: shuffled,
      currentIndex: 0,
      isFlipped: false,
    );
    await _localStorage.setInt(_sessionIndexKey, 0);
  }
}
