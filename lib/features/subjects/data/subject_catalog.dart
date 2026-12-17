import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:zhafir/shared/models/study_path.dart';

Future<List<StudyPath>> loadSubjectCatalog(AssetBundle bundle) async {
  final rows =
      jsonDecode(await bundle.loadString('assets/data/subjects.json')) as List;
  return [
    for (final row in rows.cast<Map<String, dynamic>>())
      (
        id: row['id'] as String,
        revision: 0,
        grades: (row['grades'] as List).cast<int>(),
        subject: row['subject'] as String,
        art: row['art'] as String,
        levels: [
          for (final item in row['levels'] as List)
            (
              id: item['id'] as String,
              title: item['title'] as String,
              art: item['art'] as String,
              xp: item['xp'] as int,
              coins: 10,
              lesson: parseLesson(item['lesson'] as Map<String, dynamic>),
            ),
        ],
        topic: row['topic'] == null
            ? null
            : (
                name: row['topic'] as String,
                description: row['description'] as String,
                left: row['left'] as String,
                right: row['right'] as String,
              ),
      ),
  ];
}

Lesson parseLesson(Map<String, dynamic> data) => Lesson(
  scene: data['scene'] == null
      ? null
      : LessonScene.values.byName(data['scene'] as String),
  material: data['material'] as String,
  example: data['example'] as String,
  artwork: List<String>.from(data['artwork']),
  practice: [
    _step(data, data['material'] as String),
    for (final step in data['followUps'] as List? ?? const [])
      _step(step as Map<String, dynamic>, data['material'] as String),
  ],
  pattern: List<int>.from(data['pattern'] ?? []),
  perGroup: data['perGroup'] as int? ?? 0,
);

PracticeStep _step(Map<String, dynamic> data, String material) {
  final choices = List<String>.from(data['choices'] as List);
  final index = data['correctIndex'] as int;
  final groups = data['groups'] as int? ?? 0;
  if (choices.length < 2 ||
      choices.toSet().length != choices.length ||
      choices.any((choice) => choice.trim().isEmpty) ||
      index < 0 ||
      index >= choices.length ||
      groups < 0) {
    throw const FormatException('Invalid practice step');
  }
  return (
    prompt: data['prompt'] as String,
    choices: choices,
    correctIndex: index,
    explanation: data['explanation'] as String,
    hint: data['hint'] as String? ?? material,
    groups: groups,
  );
}
