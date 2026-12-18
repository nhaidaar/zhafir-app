import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:zhafir/shared/models/lesson_png.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/study_path.dart';

import '../domain/curriculum_repository.dart';

typedef PathEntry = ({String id, String subjectId, int count});

void requireArtwork(AssetManifest manifest, Iterable<String> keys) {
  if (keys.any((key) => manifest.getAssetVariants('assets/$key.svg') == null)) {
    throw FamilyError.unsupported;
  }
}

T _decode<T>(T Function() read) {
  try {
    return read();
  } on TypeError {
    throw FamilyError.invalidData;
  } on ArgumentError {
    throw FamilyError.invalidData;
  } on FormatException {
    throw FamilyError.invalidData;
  }
}

void _check(bool valid) {
  if (!valid) throw FamilyError.invalidData;
}

String _id(String value) {
  _check(RegExp(r'^[a-zA-Z0-9_-]{1,64}$').hasMatch(value));
  return value;
}

String _text(String value) {
  _check(value.trim().isNotEmpty);
  return value;
}

List<PathEntry> readSubjects(Map<String, dynamic> data, int grade) =>
    _decode(() {
      _check(data['grade'] == grade);
      final entries = <PathEntry>[];
      final ids = <String>{};
      for (final subject
          in (data['subjects'] as List).cast<Map<String, dynamic>>()) {
        for (final path
            in (subject['paths'] as List).cast<Map<String, dynamic>>()) {
          final id = _id(path['id']);
          final int count = path['levelCount'];
          _check(ids.add(id) && count > 0);
          entries.add((id: id, subjectId: _id(subject['id']), count: count));
        }
      }
      return entries;
    });

int _coins(Map<String, dynamic> data) {
  final int coins = data.containsKey('coins') ? data['coins'] : 10;
  _check(coins >= 0);
  return coins;
}

StudyPath readPath(
  Map<String, dynamic> data,
  int grade, [
  PathEntry? entry,
]) => _decode(() {
  final Map<String, dynamic> subject = data['subject'];
  final Map<String, dynamic>? topic = data['topic'];
  final int revision = data['revision'];
  final id = _id(data['pathId']);
  _check(data['grade'] == grade && revision > 0 && grade >= 1 && grade <= 6);
  final levels = <Level>[];
  final ids = <String>{};
  for (final row in (data['levels'] as List).cast<Map<String, dynamic>>()) {
    final int xp = row['xp'];
    final level = _id(row['id']);
    _check(ids.add(level) && xp > 0 && row['position'] == levels.length + 1);
    levels.add((
      id: level,
      title: _text(row['title']),
      art: _id(row['art']),
      xp: xp,
      coins: _coins(row),
      lesson: null,
    ));
  }
  _check(levels.isNotEmpty);
  if (entry != null) {
    _check(
      entry.id == id &&
          entry.subjectId == subject['id'] &&
          entry.count == levels.length,
    );
  }
  return (
    id: id,
    grades: [grade],
    revision: revision,
    subject: _text(subject['name']),
    art: _id(subject['art']),
    levels: levels,
    topic: topic == null
        ? null
        : (
            name: _text(topic['name']),
            description: _text(topic['description']),
            left: _id(topic['left']),
            right: _id(topic['right']),
          ),
  );
});

LevelPackage readPackage(
  Map<String, dynamic> data,
  StudyPath path,
  int number,
) => _decode(() {
  if (data['schemaVersion'] != 1) throw FamilyError.unsupported;
  final level = path.levels[number - 1];
  _check(
    data['grade'] == path.grades.single &&
        data['revision'] == path.revision &&
        data['pathId'] == path.id &&
        data['position'] == number &&
        data['id'] == level.id &&
        data['title'] == level.title &&
        data['art'] == level.art &&
        data['xp'] == level.xp &&
        _coins(data) == level.coins,
  );
  return (
    path: withLesson(path, number, readDownloadedLesson(data['lesson'])),
    quiz: parseQuiz(data['quiz']),
  );
});

Future<void> requireLessonArtwork(AssetManifest manifest, Lesson lesson) async {
  for (final key in lesson.artwork.toSet()) {
    if (!key.startsWith(lessonPngPrefix)) {
      requireArtwork(manifest, [key]);
      continue;
    }
    try {
      final codec = await ui.instantiateImageCodec(lessonPngBytes(key));
      try {
        _check(codec.frameCount == 1);
        (await codec.getNextFrame()).image.dispose();
      } finally {
        codec.dispose();
      }
    } on Exception {
      throw FamilyError.invalidData;
    }
  }
}

Lesson readDownloadedLesson(Map<String, dynamic> data) {
  final lesson = parseLesson(data);
  var uploads = 0;
  for (final key in lesson.artwork) {
    if (!key.startsWith(lessonPngPrefix)) {
      _check(RegExp(r'^(subjects|objects|levels)/[a-z0-9-]+$').hasMatch(key));
      continue;
    }
    _check(++uploads <= 4);
    try {
      lessonPngBytes(key);
    } on FormatException {
      throw FamilyError.invalidData;
    }
  }
  _check(
    lesson.artwork.isNotEmpty &&
        lesson.material.trim().isNotEmpty &&
        lesson.example.trim().isNotEmpty &&
        lesson.pattern.every((count) => count > 0) &&
        lesson.perGroup >= 0 &&
        lesson.practice.every(
          (step) =>
              (step.groups == 0 || lesson.perGroup > 0) &&
              step.hint.trim().isNotEmpty &&
              step.prompt.trim().isNotEmpty &&
              step.explanation.trim().isNotEmpty,
        ),
  );
  return lesson;
}

StudyPath withLesson(StudyPath path, int number, Lesson lesson) {
  final level = path.levels[number - 1];
  final levels = [...path.levels];
  levels[number - 1] = (
    id: level.id,
    title: level.title,
    art: level.art,
    xp: level.xp,
    coins: level.coins,
    lesson: lesson,
  );
  return (
    id: path.id,
    grades: path.grades,
    revision: path.revision,
    subject: path.subject,
    art: path.art,
    topic: path.topic,
    levels: levels,
  );
}

Map<String, dynamic> savePath(StudyPath path) => {
  'grade': path.grades.single,
  'pathId': path.id,
  'revision': path.revision,
  'subject': {'name': path.subject, 'art': path.art},
  if (path.topic case final topic?)
    'topic': {
      'name': topic.name,
      'description': topic.description,
      'left': topic.left,
      'right': topic.right,
    },
  'levels': [
    for (final (i, l) in path.levels.indexed)
      {
        'id': l.id,
        'position': i + 1,
        'title': l.title,
        'art': l.art,
        'xp': l.xp,
        'coins': l.coins,
      },
  ],
};

Map<String, dynamic> saveLesson(Lesson lesson) {
  Map<String, dynamic> step(PracticeStep item) => {
    'prompt': item.prompt,
    'choices': item.choices,
    'correctIndex': item.correctIndex,
    'explanation': item.explanation,
    'hint': item.hint,
    'groups': item.groups,
  };
  return {
    'material': lesson.material,
    'example': lesson.example,
    'artwork': lesson.artwork,
    'scene': lesson.scene?.name,
    'pattern': lesson.pattern,
    'perGroup': lesson.perGroup,
    ...step(lesson.practice.first),
    'followUps': [for (final item in lesson.practice.skip(1)) step(item)],
  };
}
