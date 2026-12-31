import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/flashcard_model.dart';
import 'package:rainwater_calculator/repositories/flashcard_repository.dart';
import 'package:rainwater_calculator/viewmodels/home_viewmodel.dart';

class _FakeFlashcardRepository implements FlashcardRepository {
  @override
  Future<void> deleteFlashcard(String id) async {}

  @override
  Future<List<FlashcardModel>> getAllFlashcards() async => [];

  @override
  Future<void> saveFlashcard(FlashcardModel card) async {}
}

void main() {
  testWidgets('FLASHA app shell renders HomeScreen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          flashcardRepositoryProvider.overrideWithValue(_FakeFlashcardRepository()),
          homeViewModelProvider.overrideWith(
            (ref) => HomeViewModel(_FakeFlashcardRepository()),
          ),
        ],
        child: const FlashaApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('FLASHA'), findsOneWidget);
  });
}
