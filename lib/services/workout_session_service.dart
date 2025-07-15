import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/workout_session.dart';
import 'package:flutter/foundation.dart';

class WorkoutSessionService {
  static const String _boxName = 'workout_sessions';
  Box<WorkoutSession>? _box;
  bool _initialized = false;

  // Initialize the service
  Future<void> init() async {
    if (_initialized && _box != null) return;

    try {
      // Check if box is already open
      if (Hive.isBoxOpen(_boxName)) {
        _box = Hive.box<WorkoutSession>(_boxName);
      } else {
        _box = await Hive.openBox<WorkoutSession>(_boxName);
      }
      _initialized = true;
    } catch (e) {
      debugPrint('Error initializing workout session box: $e');
      rethrow;
    }
  }

  // Getter for box with initialization check
  Box<WorkoutSession> get box {
    if (_box == null) {
      throw Exception(
        'WorkoutSession box is not initialized. Call init() first.',
      );
    }
    return _box!;
  }

  // Safe check if initialized
  bool get isInitialized => _initialized && _box != null;

  // Save a workout session
  Future<void> saveSession(WorkoutSession session) async {
    await init();
    await box.put(session.id, session);
  }

  // Get all workout sessions with safe access
  List<WorkoutSession> getAllSessions() {
    if (!isInitialized) return [];
    return box.values.toList();
  }

  // Get a workout session by ID
  WorkoutSession? getSessionById(String id) {
    if (!isInitialized) {
      return null;
    }
    return box.get(id);
  }

  // Get recent sessions (last 10)
  List<WorkoutSession> getRecentSessions({int limit = 10}) {
    if (!isInitialized) {
      return [];
    }
    final sessions = getAllSessions();
    sessions.sort((a, b) => b.date.compareTo(a.date));
    return sessions.take(limit).toList();
  }

  // Get completed sessions
  List<WorkoutSession> getCompletedSessions() {
    if (!isInitialized) {
      return [];
    }
    return box.values.where((session) => session.completed).toList();
  }

  // Start a workout session
  Future<WorkoutSession> startSession(WorkoutSession session) async {
    await init();
    final updatedSession = session.copyWith(startTime: DateTime.now());
    await saveSession(updatedSession);
    return updatedSession;
  }

  // Complete an exercise in a session
  Future<WorkoutSession> completeExercise(
    String sessionId,
    int exerciseIndex, {
    bool completed = true,
    int? duration,
    String? notes,
  }) async {
    await init();
    final session = getSessionById(sessionId);
    if (session == null) {
      throw Exception('Session not found');
    }

    final updatedExercises = List<ExerciseCompletion>.from(session.exercises);
    updatedExercises[exerciseIndex] = updatedExercises[exerciseIndex].copyWith(
      completed: completed,
      duration: duration,
      notes: notes,
    );

    final updatedSession = session.copyWith(exercises: updatedExercises);
    await saveSession(updatedSession);
    return updatedSession;
  }

  // Complete a workout session
  Future<WorkoutSession> completeSession(
    String sessionId, {
    String? notes,
  }) async {
    await init();
    final session = getSessionById(sessionId);
    if (session == null) {
      throw Exception('Session not found');
    }

    final endTime = DateTime.now();
    int? totalDuration;

    if (session.startTime != null) {
      totalDuration = endTime.difference(session.startTime!).inSeconds;
    }

    final updatedSession = session.copyWith(
      endTime: endTime,
      totalDuration: totalDuration,
      notes: notes,
      completed: true,
    );
    await saveSession(updatedSession);
    return updatedSession;
  }

  // Delete a workout session
  Future<void> deleteSession(String id) async {
    await init();
    await box.delete(id);
  }

  // Get workout duration stats (avg, min, max)
  Map<String, int> getDurationStats() {
    if (!isInitialized) {
      return {'average': 0, 'min': 0, 'max': 0};
    }

    final completedSessions =
        getCompletedSessions().where((s) => s.totalDuration != null).toList();

    if (completedSessions.isEmpty) {
      return {'average': 0, 'min': 0, 'max': 0};
    }

    final durations = completedSessions.map((s) => s.totalDuration!).toList();
    durations.sort();

    return {
      'average': durations.reduce((a, b) => a + b) ~/ durations.length,
      'min': durations.first,
      'max': durations.last,
    };
  }

  // Get workout completion stats by day
  Map<String, int> getCompletionCountByDay() {
    if (!isInitialized) {
      return {};
    }

    final completedSessions = getCompletedSessions();
    final countByDay = <String, int>{};

    for (final session in completedSessions) {
      countByDay[session.dayId] = (countByDay[session.dayId] ?? 0) + 1;
    }

    return countByDay;
  }

  // Get a workout streak (consecutive days with completed workouts)
  int getCurrentStreak() {
    if (!isInitialized) {
      return 0;
    }

    final completedSessions = getCompletedSessions();
    if (completedSessions.isEmpty) return 0;

    // Sort by date (descending)
    completedSessions.sort((a, b) => b.date.compareTo(a.date));

    // Check if there's a workout completed today
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final latestSessionDate = DateTime(
      completedSessions.first.date.year,
      completedSessions.first.date.month,
      completedSessions.first.date.day,
    );

    if (latestSessionDate.isBefore(todayDate)) {
      // The latest workout is not from today, so no active streak
      return 0;
    }

    int streak = 1;
    DateTime expectedDate = todayDate.subtract(const Duration(days: 1));

    for (int i = 1; i < completedSessions.length; i++) {
      final sessionDate = DateTime(
        completedSessions[i].date.year,
        completedSessions[i].date.month,
        completedSessions[i].date.day,
      );

      if (sessionDate.isAtSameMomentAs(expectedDate)) {
        streak++;
        expectedDate = expectedDate.subtract(const Duration(days: 1));
      } else if (sessionDate.isBefore(expectedDate)) {
        // Found a gap, streak is broken
        break;
      }
    }

    return streak;
  }
}
