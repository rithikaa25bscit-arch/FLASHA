import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/word_model.dart';
import '../repositories/dictionary_repository.dart';

class DictionaryState {
  const DictionaryState({
    this.query = '',
    this.results = const [],
    this.suggestions = const [],
    this.history = const [],
  });

  final String query;
  final List<WordModel> results;
  final List<String> suggestions;
  final List<String> history;

  DictionaryState copyWith({
    String? query,
    List<WordModel>? results,
    List<String>? suggestions,
    List<String>? history,
  }) {
    return DictionaryState(
      query: query ?? this.query,
      results: results ?? this.results,
      suggestions: suggestions ?? this.suggestions,
      history: history ?? this.history,
    );
  }
}

final dictionaryViewModelProvider =
    StateNotifierProvider<DictionaryViewModel, DictionaryState>((ref) {
  return DictionaryViewModel(ref.watch(dictionaryRepositoryProvider));
});

class DictionaryViewModel extends StateNotifier<DictionaryState> {
  DictionaryViewModel(this._repository)
      : super(
          DictionaryState(
            results: _repository.getAllWordsAlphabetical(),
            history: _repository.getSearchHistory(),
          ),
        );

  final DictionaryRepository _repository;

  void updateQuery(String query) {
    state = state.copyWith(
      query: query,
      results: _repository.searchLocal(query),
      suggestions: _repository.getSuggestions(query),
    );
  }

  void clearQuery() {
    updateQuery('');
  }

  Future<void> recordSelection(String word) async {
    await _repository.addToSearchHistory(word);
    state = state.copyWith(history: _repository.getSearchHistory());
  }

  Future<void> clearHistory() async {
    await _repository.clearSearchHistory();
    state = state.copyWith(history: const []);
  }
}
