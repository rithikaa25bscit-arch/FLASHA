import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../models/word_model.dart';

final dictionaryRepositoryProvider = Provider<DictionaryRepository>((ref) {
  return DictionaryRepository(ref.watch(localStorageServiceProvider));
});

class DictionaryRepository {
  DictionaryRepository(this._localStorage);

  final LocalStorageService _localStorage;
  static const String _historyKey = 'dictionary_search_history';

  final List<WordModel> _localDataset = const [
    WordModel(
      word: 'Articulate',
      phonetic: '/ɑːrˈtɪk.jə.lət/',
      partOfSpeech: 'adjective',
      definition: 'Having or showing the ability to speak fluently and coherently.',
      example: 'She gave an articulate presentation to the board.',
      synonyms: ['eloquent', 'fluent', 'clear'],
      antonyms: ['inarticulate', 'hesitant'],
    ),
    WordModel(
      word: 'Benevolent',
      phonetic: '/bəˈnev.əl.ənt/',
      partOfSpeech: 'adjective',
      definition: 'Well meaning and kindly.',
      example: 'A benevolent mentor helped guide the new team.',
      synonyms: ['kind', 'generous', 'compassionate'],
      antonyms: ['malevolent', 'cruel'],
    ),
    WordModel(
      word: 'Candid',
      phonetic: '/ˈkæn.dɪd/',
      partOfSpeech: 'adjective',
      definition: 'Truthful and straightforward; frank.',
      example: 'He offered a candid assessment of the project.',
      synonyms: ['frank', 'honest', 'direct'],
      antonyms: ['evasive', 'guarded'],
    ),
    WordModel(
      word: 'Diligent',
      phonetic: '/ˈdɪl.ɪ.dʒənt/',
      partOfSpeech: 'adjective',
      definition: 'Having or showing care and conscientiousness in one\'s work.',
      example: 'Diligent practice leads to steady improvement.',
      synonyms: ['industrious', 'thorough', 'attentive'],
      antonyms: ['lazy', 'careless'],
    ),
    WordModel(
      word: 'Eloquent',
      phonetic: '/ˈel.ə.kwənt/',
      partOfSpeech: 'adjective',
      definition: 'Fluent or persuasive in speaking or writing.',
      example: 'His eloquent speech inspired the audience.',
      synonyms: ['expressive', 'persuasive', 'fluent'],
      antonyms: ['inarticulate', 'halting'],
    ),
    WordModel(
      word: 'Frugal',
      phonetic: '/ˈfruː.ɡəl/',
      partOfSpeech: 'adjective',
      definition: 'Sparing or economical with regard to money or food.',
      example: 'Living a frugal lifestyle helped them save quickly.',
      synonyms: ['thrifty', 'economical', 'prudent'],
      antonyms: ['extravagant', 'wasteful'],
    ),
    WordModel(
      word: 'Lucid',
      phonetic: '/ˈluː.sɪd/',
      partOfSpeech: 'adjective',
      definition: 'Expressed clearly; easy to understand.',
      example: 'The author provided a lucid explanation of the theory.',
      synonyms: ['clear', 'intelligible', 'coherent'],
      antonyms: ['confusing', 'obscure'],
    ),
    WordModel(
      word: 'Resilient',
      phonetic: '/rɪˈzɪl.i.ənt/',
      partOfSpeech: 'adjective',
      definition: 'Able to withstand or recover quickly from difficult conditions.',
      example: 'Resilient learners treat mistakes as feedback.',
      synonyms: ['adaptable', 'tough', 'buoyant'],
      antonyms: ['fragile', 'vulnerable'],
    ),
  ];

  List<WordModel> getAllWordsAlphabetical() {
    final sorted = List<WordModel>.from(_localDataset)
      ..sort((a, b) => a.word.compareTo(b.word));
    return sorted;
  }

  List<WordModel> searchLocal(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getAllWordsAlphabetical();
    return getAllWordsAlphabetical()
        .where((w) => w.word.toLowerCase().contains(q))
        .toList();
  }

  List<String> getSuggestions(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return getAllWordsAlphabetical()
        .where((w) => w.word.toLowerCase().startsWith(q))
        .map((w) => w.word)
        .take(5)
        .toList();
  }

  /// Hook for future remote dictionary API integration.
  Future<WordModel?> fetchFromApi(String word) async => null;

  List<String> getSearchHistory() {
    return _localStorage.getStringList(_historyKey);
  }

  Future<void> addToSearchHistory(String word) async {
    final current = List<String>.from(getSearchHistory());
    current.remove(word);
    current.insert(0, word);
    if (current.length > 10) {
      current.removeRange(10, current.length);
    }
    await _localStorage.setStringList(_historyKey, current);
  }

  Future<void> clearSearchHistory() async {
    await _localStorage.setStringList(_historyKey, const []);
  }
}
