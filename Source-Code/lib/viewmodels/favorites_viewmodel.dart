import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';

final favoritesViewModelProvider =
    StateNotifierProvider<FavoritesViewModel, Set<String>>((ref) {
  return FavoritesViewModel(ref.watch(localStorageServiceProvider));
});

class FavoritesViewModel extends StateNotifier<Set<String>> {
  FavoritesViewModel(this._localStorage)
      : super(_localStorage.getStringList(_favoritesKey).toSet());

  final LocalStorageService _localStorage;
  static const String _favoritesKey = 'favorite_words';

  bool isFavorite(String word) => state.contains(word);

  Future<void> toggleFavorite(String word) async {
    final updated = Set<String>.from(state);
    if (updated.contains(word)) {
      updated.remove(word);
    } else {
      updated.add(word);
    }
    state = updated;
    await _localStorage.setStringList(_favoritesKey, updated.toList());
  }
}
