import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_question_model.dart';

class QuizState {
  const QuizState({
    required this.questions,
    this.currentIndex = 0,
    this.selectedOptionIndex,
    this.score = 0,
    this.isFinished = false,
  });

  final List<QuizQuestionModel> questions;
  final int currentIndex;
  final int? selectedOptionIndex;
  final int score;
  final bool isFinished;

  bool get isAnswered => selectedOptionIndex != null;

  QuizQuestionModel get currentQuestion => questions[currentIndex];

  QuizState copyWith({
    List<QuizQuestionModel>? questions,
    int? currentIndex,
    int? selectedOptionIndex,
    bool clearSelection = false,
    int? score,
    bool? isFinished,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedOptionIndex: clearSelection
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      score: score ?? this.score,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}

final quizViewModelProvider =
    StateNotifierProvider<QuizViewModel, QuizState>((ref) {
  return QuizViewModel();
});

class QuizViewModel extends StateNotifier<QuizState> {
  QuizViewModel() : super(const QuizState(questions: _defaultQuestions));

  static const List<QuizQuestionModel> _defaultQuestions = [
    QuizQuestionModel(
      type: QuizQuestionType.meaning,
      prompt: 'What does "Eloquent" mean?',
      options: [
        'Fluent or persuasive in speaking or writing',
        'Shy and reluctant to speak',
        'Lasting for a very short time',
        'Careless with money',
      ],
      correctIndex: 0,
      explanation:
          '"Eloquent" describes someone who speaks or writes fluently and persuasively.',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.correctWord,
      prompt: 'Which word means "truthful and straightforward; frank"?',
      options: ['Frugal', 'Candid', 'Ephemeral', 'Hostile'],
      correctIndex: 1,
      explanation:
          '"Candid" means truthful, open, and straightforward.',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.synonym,
      prompt: 'Choose a synonym for "Diligent":',
      options: ['Lazy', 'Careless', 'Industrious', 'Fragile'],
      correctIndex: 2,
      explanation:
          '"Industrious" means hardworking and diligent.',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.antonym,
      prompt: 'Choose an antonym for "Resilient":',
      options: ['Adaptable', 'Tough', 'Fragile', 'Buoyant'],
      correctIndex: 2,
      explanation:
          '"Fragile" is the opposite of resilient (able to recover quickly).',
    ),
    QuizQuestionModel(
      type: QuizQuestionType.sentenceCompletion,
      prompt:
          'Complete the sentence: "The author provided a _____ explanation that everyone understood."',
      options: ['lucid', 'obscure', 'halting', 'malevolent'],
      correctIndex: 0,
      explanation:
          '"Lucid" means expressed clearly and easy to understand.',
    ),
  ];

  void selectOption(int index) {
    // Prevent duplicate submissions for the same question.
    if (state.isAnswered || state.isFinished) return;

    final isCorrect = index == state.currentQuestion.correctIndex;
    state = state.copyWith(
      selectedOptionIndex: index,
      score: isCorrect ? state.score + 1 : state.score,
    );
  }

  void nextQuestion() {
    if (!state.isAnswered) return;
    if (state.currentIndex + 1 >= state.questions.length) {
      state = state.copyWith(isFinished: true);
    } else {
      state = state.copyWith(
        currentIndex: state.currentIndex + 1,
        clearSelection: true,
      );
    }
  }

  void restartQuiz() {
    state = const QuizState(questions: _defaultQuestions);
  }
}
