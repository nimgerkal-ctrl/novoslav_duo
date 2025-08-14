
import 'dart:convert';

enum Script { latin, cyrillic, hebrew }

String scriptLabel(Script s) {
  switch (s) {
    case Script.latin: return "Łaciński";
    case Script.cyrillic: return "Cyrylica";
    case Script.hebrew: return "Hebrajski";
  }
}

Script scriptFromString(String s) {
  switch (s) {
    case "latin": return Script.latin;
    case "cyrillic": return Script.cyrillic;
    case "hebrew": return Script.hebrew;
    default: return Script.latin;
  }
}

String scriptToString(Script s) {
  switch (s) {
    case Script.latin: return "latin";
    case Script.cyrillic: return "cyrillic";
    case Script.hebrew: return "hebrew";
  }
}

class CardTriple {
  final String latin;
  final String cyrillic;
  final String hebrew;
  final String pl;

  CardTriple({required this.latin, required this.cyrillic, required this.hebrew, required this.pl});

  factory CardTriple.fromJson(Map<String, dynamic> j) => CardTriple(
    latin: j['latin'] as String,
    cyrillic: j['cyrillic'] as String,
    hebrew: j['hebrew'] as String,
    pl: j['pl'] as String,
  );

  Map<String, dynamic> toJson() => {
    'latin': latin, 'cyrillic': cyrillic, 'hebrew': hebrew, 'pl': pl
  };

  String byScript(Script s) {
    switch (s) {
      case Script.latin: return latin;
      case Script.cyrillic: return cyrillic;
      case Script.hebrew: return hebrew;
    }
  }
}

enum ExerciseType { multipleChoice, match, typeIn }

class Exercise {
  final ExerciseType type;
  final String promptPl;             // pytanie po polsku
  final List<CardTriple> options;    // opcje (dla multipleChoice) lub para do dopasowania
  final int correctIndex;            // dla multipleChoice

  Exercise({
    required this.type,
    required this.promptPl,
    required this.options,
    this.correctIndex = 0,
  });

  factory Exercise.fromJson(Map<String, dynamic> j) {
    ExerciseType t;
    switch (j['type'] as String) {
      case 'multipleChoice': t = ExerciseType.multipleChoice; break;
      case 'match': t = ExerciseType.match; break;
      case 'typeIn': t = ExerciseType.typeIn; break;
      default: t = ExerciseType.multipleChoice;
    }
    final options = ((j['options'] ?? []) as List).map((e) => CardTriple.fromJson(e)).toList();
    return Exercise(
      type: t,
      promptPl: j['promptPl'] ?? '',
      options: options,
      correctIndex: j['correctIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'promptPl': promptPl,
    'options': options.map((e) => e.toJson()).toList(),
    'correctIndex': correctIndex,
  };
}

class Lesson {
  final String id;
  final String title;
  final List<CardTriple> vocab;
  final List<Exercise> exercises;
  final int xpReward;

  Lesson({
    required this.id,
    required this.title,
    required this.vocab,
    required this.exercises,
    this.xpReward = 10,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
    id: j['id'],
    title: j['title'],
    vocab: ((j['vocab'] ?? []) as List).map((e) => CardTriple.fromJson(e)).toList(),
    exercises: ((j['exercises'] ?? []) as List).map((e) => Exercise.fromJson(e)).toList(),
    xpReward: j['xpReward'] ?? 10,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'vocab': vocab.map((e) => e.toJson()).toList(),
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'xpReward': xpReward,
  };
}

class CourseData {
  final List<Lesson> lessons;
  CourseData(this.lessons);

  factory CourseData.fromJson(Map<String, dynamic> j) => CourseData(
    ((j['lessons'] ?? []) as List).map((e) => Lesson.fromJson(e)).toList()
  );
}
