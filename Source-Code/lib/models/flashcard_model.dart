class FlashcardModel {
  const FlashcardModel({
    required this.id,
    required this.title,
    required this.front,
    required this.back,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String front;
  final String back;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'front': front,
      'back': back,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FlashcardModel.fromMap(Map<String, dynamic> map) {
    return FlashcardModel(
      id: map['id'] as String,
      title: map['title'] as String,
      front: map['front'] as String,
      back: map['back'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
