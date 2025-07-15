//import 'package:flutter/foundation.dart';

class ExerciseCompletion {
  final String exercise;
  final bool completed;
  final int? duration; // in seconds
  final String? notes;

  ExerciseCompletion({
    required this.exercise,
    this.completed = false,
    this.duration,
    this.notes,
  });

  ExerciseCompletion copyWith({
    String? exercise,
    bool? completed,
    int? duration,
    String? notes,
  }) {
    return ExerciseCompletion(
      exercise: exercise ?? this.exercise,
      completed: completed ?? this.completed,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exercise': exercise,
      'completed': completed,
      'duration': duration,
      'notes': notes,
    };
  }

  factory ExerciseCompletion.fromJson(Map<String, dynamic> json) {
    return ExerciseCompletion(
      exercise: json['exercise'],
      completed: json['completed'],
      duration: json['duration'],
      notes: json['notes'],
    );
  }
}

class WorkoutSession {
  final String id;
  final String dayId; // e.g., "Day 1", "Day 2"
  final DateTime date;
  final List<ExerciseCompletion> exercises;
  final DateTime? startTime;
  final DateTime? endTime;
  final int? totalDuration; // in seconds
  final String? notes;
  final bool completed;

  WorkoutSession({
    required this.id,
    required this.dayId,
    required this.date,
    required this.exercises,
    this.startTime,
    this.endTime,
    this.totalDuration,
    this.notes,
    this.completed = false,
  });

  WorkoutSession copyWith({
    String? id,
    String? dayId,
    DateTime? date,
    List<ExerciseCompletion>? exercises,
    DateTime? startTime,
    DateTime? endTime,
    int? totalDuration,
    String? notes,
    bool? completed,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      dayId: dayId ?? this.dayId,
      date: date ?? this.date,
      exercises: exercises ?? this.exercises,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      totalDuration: totalDuration ?? this.totalDuration,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dayId': dayId,
      'date': date.toIso8601String(),
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'totalDuration': totalDuration,
      'notes': notes,
      'completed': completed,
    };
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'],
      dayId: json['dayId'],
      date: DateTime.parse(json['date']),
      exercises:
          (json['exercises'] as List)
              .map((e) => ExerciseCompletion.fromJson(e))
              .toList(),
      startTime:
          json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      totalDuration: json['totalDuration'],
      notes: json['notes'],
      completed: json['completed'] ?? false,
    );
  }

  // Get the completion percentage of the workout
  double get completionPercentage {
    if (exercises.isEmpty) return 0.0;
    final completedCount = exercises.where((e) => e.completed).length;
    return (completedCount / exercises.length) * 100;
  }

  // Get the count of completed exercises
  int get completedExercisesCount {
    return exercises.where((e) => e.completed).length;
  }

  // Create a new workout session from a workout plan
  static WorkoutSession createFromPlan(String dayId, List<String> exercises) {
    final exerciseCompletions =
        exercises.map((e) => ExerciseCompletion(exercise: e)).toList();

    return WorkoutSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dayId: dayId,
      date: DateTime.now(),
      exercises: exerciseCompletions,
      startTime: null,
      endTime: null,
      totalDuration: null,
      notes: null,
      completed: false,
    );
  }
}
