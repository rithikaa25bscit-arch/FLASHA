import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/flashcard_model.dart';
import '../repositories/flashcard_repository.dart';

final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, AsyncValue<List<FlashcardModel>>>((ref) {
  return HomeViewModel(ref.watch(flashcardRepositoryProvider));
});

class HomeViewModel extends StateNotifier<AsyncValue<List<FlashcardModel>>> {
  HomeViewModel(this._repository) : super(const AsyncValue.loading()) {
    loadFlashcards();
  }

  final FlashcardRepository _repository;

  Future<void> loadFlashcards() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_repository.getAllFlashcards);
  }

  Future<void> addFlashcard(FlashcardModel card) async {
    await _repository.saveFlashcard(card);
    await loadFlashcards();
  }

  Future<void> deleteFlashcard(String id) async {
    await _repository.deleteFlashcard(id);
    await loadFlashcards();
  }
}
