import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../models/quiz_question_model.dart';

class DailyChallengeState {
  const DailyChallengeState({
    required this.questions,
    this.currentIndex = 0,
    this.selectedOptionIndex,
    this.score = 0,
    this.isCompletedToday = false,
    this.history = const [],
  });

  final List<QuizQuestionModel> questions;
  final int currentIndex;
  final int? selectedOptionIndex;
  final int score;
  final bool isCompletedToday;
  final List<String> history;

  bool get isAnswered => selectedOptionIndex != null;
  QuizQuestionModel get currentQuestion => questions[currentIndex];

  DailyChallengeState copyWith({
    List<QuizQuestionModel>? questions,
    int? currentIndex,
    int? selectedOptionIndex,
    bool clearSelection = false,
    int? score,
    bool? isCompletedToday,
    List<String>? history,
  }) {
    return DailyChallengeState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedOptionIndex: clearSelection
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      score: score ?? this.score,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
      history: history ?? this.history,
    );
  }
}

final dailyChallengeViewModelProvider =
    StateNotifierProvider<DailyChallengeViewModel, DailyChallengeState>((ref) {
  return DailyChallengeViewModel(ref.watch(localStorageServiceProvider));
});

class DailyChallengeViewModel extends StateNotifier<DailyChallengeState> {
  DailyChallengeViewModel(this._localStorage)
      : super(
          DailyChallengeState(
            questions: _dailyQuestions,
            isCompletedToday: _isDoneToday(_localStorage),
            score: _localStorage.getInt(_todayScoreKey()) ?? 0,
            history: _localStorage.getStringList(_historyKey),
          ),
        );

  final LocalStorageService _localStorage;
  static const String _historyKey = 'daily_challenge_history';

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String _todayDoneKey() => 'daily_done_${_todayKey()}';
  static String _todayScoreKey() => 'daily_score_${_todayKey()}';

  static bool _isDoneToday(LocalStorageService storage) {
    return (storage.getInt(_todayDoneKey()) ?? 0) == 1;
  }

  static const List<QuizQuestionModel> _dailyQuestions = [
    QuizQuestionModel(
      type: QuizQuestionType.meaning,
      prompt: 'What does "Benevolent" mean?',
      options: [
        'Well meaning and kindly',
        'Harsh and unforgiving',
        'Quickly forgotten',
        'Economical with money',
      ],
      correctIndex: 0,
      explanation: '"Benevolent" means well meaning and kindly.',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.synonym,
      prompt: 'Choose a synonym for "Articulate":',
      options: ['Hesitant', 'Eloquent', 'Obscure', 'Fragile'],
      correctIndex: 1,
      explanation: '"Eloquent" is a synonym for articulate.',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.sentenceCompletion,
      prompt: 'Complete: "Living a _____ lifestyle helped them save quickly."',
      options: ['wasteful', 'frugal', 'turbulent', 'hostile'],
      correctIndex: 1,
      explanation: '"Frugal" means economical and sparing with money.',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.meaning,
      prompt: 'What does "Ephemeral" mean?',
      options: [
        'Present everywhere',
        'Lasting for a very short time',
        'Expressed clearly',
        'Able to recover quickly',
      ],
      correctIndex: 1,
      explanation: '"Ephemeral" means lasting for a very short time.',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.synonym,
      prompt: 'Choose a synonym for "Serene":',
      options: ['Agitated', 'Tranquil', 'Verbose', 'Scarce'],
      correctIndex: 1,
      explanation: '"Tranquil" means calm and peaceful, like serene.',
    ),
  ];

  void selectOption(int index) {
    if (state.isCompletedToday || state.isAnswered) return;
    final isCorrect = index == state.currentQuestion.correctIndex;
    state = state.copyWith(
      selectedOptionIndex: index,
      score: isCorrect ? state.score + 1 : state.score,
    );
  }

  Future<void> nextQuestion() async {
    if (!state.isAnswered || state.isCompletedToday) return;

    if (state.currentIndex + 1 >= state.questions.length) {
      final entry = '${_todayKey()} • ${state.score}/${state.questions.length}';
      final updatedHistory = [entry, ...state.history];
      state = state.copyWith(
        isCompletedToday: true,
        history: updatedHistory,
      );
      await _localStorage.setInt(_todayDoneKey(), 1);
      await _localStorage.setInt(_todayScoreKey(), state.score);
      await _localStorage.setStringList(_historyKey, updatedHistory);
    } else {
      state = state.copyWith(
        currentIndex: state.currentIndex + 1,
        clearSelection: true,
      );
    }
  }
}
