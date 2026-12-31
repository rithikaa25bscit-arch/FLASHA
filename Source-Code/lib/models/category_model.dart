import 'package:flutter/material.dart';

import 'word_model.dart';

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.words,
  });

  final String id;
  final String name;
  final IconData icon;
  final List<WordModel> words;

  int get wordCount => words.length;
}
