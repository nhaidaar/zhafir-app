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
              lesson: _lesson(item['lesson'] as Map<String, dynamic>),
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

Lesson _lesson(Map<String, dynamic> data) => Lesson(
  material: data['material'] as String,
  example: data['example'] as String,
  artwork: (data['artwork'] as List).cast<String>(),
  prompt: data['prompt'] as String,
  choices: (data['choices'] as List).cast<String>(),
  correctIndex: data['correctIndex'] as int,
  explanation: data['explanation'] as String,
  pattern: (data['pattern'] as List?)?.cast<int>() ?? const [],
  groups: data['groups'] as int? ?? 0,
  perGroup: data['perGroup'] as int? ?? 0,
);
