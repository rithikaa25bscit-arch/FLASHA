import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../models/category_model.dart';
import '../repositories/category_repository.dart';

class CategoryState {
  const CategoryState({
    this.query = '',
    this.categories = const [],
    this.learnedWords = const {},
  });

  final String query;
  final List<CategoryModel> categories;
  final Set<String> learnedWords;

  CategoryState copyWith({
    String? query,
    List<CategoryModel>? categories,
    Set<String>? learnedWords,
  }) {
    return CategoryState(
      query: query ?? this.query,
      categories: categories ?? this.categories,
      learnedWords: learnedWords ?? this.learnedWords,
    );
  }
}

final categoryViewModelProvider =
    StateNotifierProvider<CategoryViewModel, CategoryState>((ref) {
  return CategoryViewModel(
    ref.watch(categoryRepositoryProvider),
    ref.watch(localStorageServiceProvider),
  );
});

class CategoryViewModel extends StateNotifier<CategoryState> {
  CategoryViewModel(this._repository, this._localStorage)
      : super(
          CategoryState(
            categories: _repository.getAllCategories(),
            learnedWords: _localStorage.getStringList(_learnedKey).toSet(),
          ),
        );

  final CategoryRepository _repository;
  final LocalStorageService _localStorage;
  static const String _learnedKey = 'learned_category_words';

  void updateQuery(String query) {
    final q = query.trim().toLowerCase();
    final all = _repository.getAllCategories();
    final filtered = q.isEmpty
        ? all
        : all.where((c) => c.name.toLowerCase().contains(q)).toList();
    state = state.copyWith(query: query, categories: filtered);
  }

  Future<void> toggleWordLearned(String word) async {
    final updated = Set<String>.from(state.learnedWords);
    if (updated.contains(word)) {
      updated.remove(word);
    } else {
      updated.add(word);
    }
    state = state.copyWith(learnedWords: updated);
    await _localStorage.setStringList(_learnedKey, updated.toList());
  }

  int learnedCountFor(CategoryModel category) {
    return category.words
        .where((w) => state.learnedWords.contains(w.word))
        .length;
  }
}
