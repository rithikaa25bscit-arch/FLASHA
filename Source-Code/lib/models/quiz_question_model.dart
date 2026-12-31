enum QuizQuestionType {
  meaning,
  correctWord,
  synonym,
  antonym,
  sentenceCompletion,
}

class QuizQuestionModel {
  const QuizQuestionModel({
    required this.type,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final QuizQuestionType type;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
