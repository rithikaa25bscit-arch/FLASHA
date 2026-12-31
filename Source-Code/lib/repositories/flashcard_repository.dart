import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../core/services/database_service.dart';
import '../models/flashcard_model.dart';

final flashcardRepositoryProvider = Provider<FlashcardRepository>((ref) {
  return FlashcardRepository(ref.watch(databaseServiceProvider));
});

class FlashcardRepository {
  FlashcardRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<List<FlashcardModel>> getAllFlashcards() async {
    final db = await _databaseService.database;
    final rows = await db.query('flashcards', orderBy: 'created_at DESC');
    return rows.map(FlashcardModel.fromMap).toList();
  }

  Future<void> saveFlashcard(FlashcardModel card) async {
    final db = await _databaseService.database;
    await db.insert(
      'flashcards',
      card.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteFlashcard(String id) async {
    final db = await _databaseService.database;
    await db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }
}
