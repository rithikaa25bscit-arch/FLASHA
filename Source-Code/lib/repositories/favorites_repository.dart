import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../core/services/database_service.dart';
import '../models/word_model.dart';

class FavoriteWordEntry {
  const FavoriteWordEntry({
    required this.word,
    required this.category,
  });

  final WordModel word;
  final String category;
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepository(ref.watch(databaseServiceProvider));
});

class FavoritesRepository {
  FavoritesRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<List<FavoriteWordEntry>> getAllFavorites() async {
    final db = await _databaseService.database;
    final rows = await db.query('favorites', orderBy: 'created_at DESC');
    return rows.map((row) {
      return FavoriteWordEntry(
        category: row['category'] as String,
        word: WordModel(
          word: row['word'] as String,
          phonetic: row['phonetic'] as String,
          partOfSpeech: row['part_of_speech'] as String,
          definition: row['definition'] as String,
          example: row['example'] as String,
        ),
      );
    }).toList();
  }

  Future<void> addFavorite(
    WordModel word, {
    String category = 'General',
  }) async {
    final db = await _databaseService.database;
    await db.insert(
      'favorites',
      {
        'word': word.word,
        'phonetic': word.phonetic,
        'part_of_speech': word.partOfSpeech,
        'definition': word.definition,
        'example': word.example,
        'category': category,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(String word) async {
    final db = await _databaseService.database;
    await db.delete('favorites', where: 'word = ?', whereArgs: [word]);
  }
}
