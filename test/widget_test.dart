// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_schedule/main.dart';
import 'package:workout_schedule/services/weight_service.dart';
import 'package:workout_schedule/services/workout_session_service.dart';
import 'package:workout_schedule/services/remote_config_service.dart';
import 'package:workout_schedule/models/weight_entry.dart';
import 'package:workout_schedule/models/workout_session.dart';
import 'package:hive/hive.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

// Minimal fake classes for testing
class FakeWeightService implements WeightService {
  @override
  Future<void> addWeightEntry(WeightEntry entry) async {}
  @override
  Future<void> clearAllEntries() async {}
  @override
  Future<void> deleteEntry(int index) async {}
  @override
  Future<List<WeightEntry>> getAllEntries() async => [];
  @override
  Future<List<WeightEntry>> getEntriesSortedByDate() async => [];
  @override
  Future<void> init() async {}
  @override
  Future<void> updateEntry(int index, WeightEntry updatedEntry) async {}
  @override
  Future<WeightEntry?> getLatestEntry() async => null;
}

class FakeWorkoutSessionService implements WorkoutSessionService {
  @override
  Future<void> init() async {}
  @override
  Future<void> saveSession(WorkoutSession session) async {}
  @override
  List<WorkoutSession> getAllSessions() => [];
  @override
  WorkoutSession? getSessionById(String id) => null;
  @override
  List<WorkoutSession> getRecentSessions({int limit = 10}) => [];
  @override
  List<WorkoutSession> getCompletedSessions() => [];
  @override
  Future<WorkoutSession> startSession(WorkoutSession session) async => session;
  @override
  Future<WorkoutSession> completeExercise(
    String sessionId,
    int exerciseIndex, {
    bool completed = true,
    int? duration,
    String? notes,
  }) async => WorkoutSession(
    id: '',
    date: DateTime.now(),
    exercises: [],
    completed: false,
    dayId: '',
  );
  @override
  Future<WorkoutSession> completeSession(
    String sessionId, {
    String? notes,
  }) async => WorkoutSession(
    id: '',
    date: DateTime.now(),
    exercises: [],
    completed: false,
    dayId: '',
  );
  @override
  Future<void> deleteSession(String id) async {}
  @override
  Map<String, int> getDurationStats() => {'average': 0, 'min': 0, 'max': 0};
  @override
  Map<String, int> getCompletionCountByDay() => {};
  @override
  int getCurrentStreak() => 0;
  @override
  bool get isInitialized => true;
  @override
  Box<WorkoutSession> get box => throw UnimplementedError();
}

class FakeRemoteConfigService implements RemoteConfigService {
  @override
  Future<void> init() async {}
  @override
  Future<bool> fetchAndActivate() async => false;
  @override
  Future<bool> activate() async => false;
  @override
  String getRawValue(String key) => '';
  @override
  String get url => '';
  @override
  bool get hasValidUrl => false;
  @override
  Stream<RemoteConfigUpdate> get onConfigUpdated => const Stream.empty();
}

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MyApp(
        weightService: FakeWeightService(),
        workoutSessionService: FakeWorkoutSessionService(),
        remoteConfigService: FakeRemoteConfigService(),
      ),
    );

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
