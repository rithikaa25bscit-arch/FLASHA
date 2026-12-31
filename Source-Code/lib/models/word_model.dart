class WordModel {
  const WordModel({
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String definition;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;
}
