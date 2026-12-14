import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/study_path.dart';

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
        firstLevel: row['firstLevel'] as String,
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
