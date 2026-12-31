import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../core/services/database_service.dart';
import '../core/services/local_storage_service.dart';
import '../models/word_model.dart';

final dictionaryRepositoryProvider = Provider<DictionaryRepository>((ref) {
  return DictionaryRepository(
    ref.watch(localStorageServiceProvider),
    ref.watch(databaseServiceProvider),
  );
});

class DictionaryRepository {
  DictionaryRepository(this._localStorage, this._databaseService);

  final LocalStorageService _localStorage;
  final DatabaseService _databaseService;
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

  /// Imports a JSON array of vocabulary words and stores them offline in SQLite.
  Future<int> importDatasetFromJson(String jsonString) async {
    final decoded = jsonDecode(jsonString);
    if (decoded is! List) return 0;

    final db = await _databaseService.database;
    int imported = 0;
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final word = WordModel.fromJson(item);
        await db.insert(
          'vocabulary',
          {'word': word.word, 'payload': jsonEncode(word.toJson())},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        imported++;
      }
    }
    return imported;
  }

  /// Loads offline words stored in SQLite.
  Future<List<WordModel>> getOfflineVocabulary() async {
    final db = await _databaseService.database;
    final rows = await db.query('vocabulary');
    return rows
        .map((r) => WordModel.fromJson(
              jsonDecode(r['payload'] as String) as Map<String, dynamic>,
            ))
        .toList();
  }

  /// Queries the public dictionary API and caches the result offline.
  Future<WordModel?> fetchFromApi(String word) async {
    final trimmed = word.trim();
    if (trimmed.isEmpty) return null;

    final client = HttpClient();
    try {
      final uri = Uri.parse(
        'https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(trimmed)}',
      );
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) return null;

      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! List || decoded.isEmpty) return null;

      final entry = decoded.first as Map<String, dynamic>;
      final meanings = entry['meanings'] as List<dynamic>? ?? const [];
      final firstMeaning = meanings.isNotEmpty
          ? meanings.first as Map<String, dynamic>
          : <String, dynamic>{};
      final definitions =
          firstMeaning['definitions'] as List<dynamic>? ?? const [];
      final firstDef = definitions.isNotEmpty
          ? definitions.first as Map<String, dynamic>
          : <String, dynamic>{};

      final model = WordModel(
        word: (entry['word'] as String?) ?? trimmed,
        phonetic: (entry['phonetic'] as String?) ?? '',
        partOfSpeech: (firstMeaning['partOfSpeech'] as String?) ?? 'word',
        definition: (firstDef['definition'] as String?) ??
            'No definition available.',
        example: (firstDef['example'] as String?) ?? '',
        synonyms: (firstMeaning['synonyms'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        antonyms: (firstMeaning['antonyms'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );

      final db = await _databaseService.database;
      await db.insert(
        'vocabulary',
        {'word': model.word, 'payload': jsonEncode(model.toJson())},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return model;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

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
