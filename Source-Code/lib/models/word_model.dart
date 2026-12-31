class WordModel {
  const WordModel({
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    this.synonyms = const [],
    this.antonyms = const [],
    this.category = 'General',
    this.difficulty = 'Intermediate',
  });

  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String definition;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;
  final String category;
  final String difficulty;

  factory WordModel.fromJson(Map<String, dynamic> json) {
    final word = (json['word'] as String?)?.trim() ?? '';
    return WordModel(
      word: word.isEmpty ? 'Unknown' : word,
      phonetic: (json['phonetic'] as String?)?.trim() ?? '',
      partOfSpeech: (json['partOfSpeech'] as String?)?.trim() ?? 'word',
      definition: (json['definition'] as String?)?.trim() ??
          'No definition available.',
      example: (json['example'] as String?)?.trim() ?? '',
      synonyms: (json['synonyms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
      antonyms: (json['antonyms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList() ??
          const [],
      category: (json['category'] as String?)?.trim() ?? 'General',
      difficulty: (json['difficulty'] as String?)?.trim() ?? 'Intermediate',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'phonetic': phonetic,
      'partOfSpeech': partOfSpeech,
      'definition': definition,
      'example': example,
      'synonyms': synonyms,
      'antonyms': antonyms,
      'category': category,
      'difficulty': difficulty,
    };
  }
}
