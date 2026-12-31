import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/word_model.dart';
import '../repositories/dictionary_repository.dart';
import '../repositories/favorites_repository.dart';

final favoriteEntriesProvider = FutureProvider<List<FavoriteWordEntry>>((ref) {
  ref.watch(favoritesViewModelProvider);
  return ref.watch(favoritesRepositoryProvider).getAllFavorites();
});

final favoritesViewModelProvider =
    StateNotifierProvider<FavoritesViewModel, Set<String>>((ref) {
  return FavoritesViewModel(
    ref.watch(favoritesRepositoryProvider),
    ref.watch(dictionaryRepositoryProvider),
  );
});

class FavoritesViewModel extends StateNotifier<Set<String>> {
  FavoritesViewModel(this._repository, this._dictionaryRepository)
      : super(const {}) {
    _load();
  }

  final FavoritesRepository _repository;
  final DictionaryRepository _dictionaryRepository;

  Future<void> _load() async {
    final entries = await _repository.getAllFavorites();
    state = entries.map((e) => e.word.word).toSet();
  }

  bool isFavorite(String word) => state.contains(word);

  Future<void> toggleFavorite(String word) async {
    final updated = Set<String>.from(state);
    if (updated.contains(word)) {
      updated.remove(word);
      state = updated;
      await _repository.removeFavorite(word);
    } else {
      updated.add(word);
      state = updated;
      final match = _dictionaryRepository
          .getAllWordsAlphabetical()
          .where((w) => w.word == word)
          .firstOrNull;
      await _repository.addFavorite(
        match ??
            WordModel(
              word: word,
              phonetic: '',
              partOfSpeech: 'word',
              definition: 'Saved vocabulary word',
              example: '',
            ),
      );
    }
  }

  Future<void> removeFavorite(String word) async {
    final updated = Set<String>.from(state)..remove(word);
    state = updated;
    await _repository.removeFavorite(word);
  }
}
