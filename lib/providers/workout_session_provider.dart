import 'package:flutter/foundation.dart';
import '../models/workout_session.dart';
//import '../models/workout_plan.dart';
import '../services/workout_session_service.dart';

class WorkoutSessionProvider with ChangeNotifier {
  final WorkoutSessionService _sessionService;

  List<WorkoutSession> _allSessions = [];
  List<WorkoutSession> _recentSessions = [];
  bool _isLoading = false;
  String? _error;
  WorkoutSession? _activeSession;
  bool _initialized = false;

  // Constructor with optional service parameter
  WorkoutSessionProvider({WorkoutSessionService? service})
    : _sessionService = service ?? WorkoutSessionService();

  // Getters
  List<WorkoutSession> get allSessions => _allSessions;
  List<WorkoutSession> get recentSessions => _recentSessions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  WorkoutSession? get activeSession => _activeSession;
  bool get initialized => _initialized;

  // Stats getters with initialization check
  Map<String, int> get durationStats {
    try {
      _ensureInitialized();
      return _sessionService.getDurationStats();
    } catch (e) {
      debugPrint('Error getting duration stats: $e');
      return {'average': 0, 'min': 0, 'max': 0};
    }
  }

  Map<String, int> get completionsByDay {
    try {
      _ensureInitialized();
      return _sessionService.getCompletionCountByDay();
    } catch (e) {
      debugPrint('Error getting completions by day: $e');
      return {};
    }
  }

  int get currentStreak {
    try {
      _ensureInitialized();
      return _sessionService.getCurrentStreak();
    } catch (e) {
      debugPrint('Error getting current streak: $e');
      return 0;
    }
  }

  // Synchronous initialization method
  void initSync() {
    if (_initialized) return;

    try {
      _isLoading = true;
      _error = null;

      // Initialize synchronously without await
      if (!_sessionService.isInitialized) {
        _sessionService.init(); // Start the initialization but don't await
      }

      // Load sessions synchronously
      _allSessions = _sessionService.getAllSessions();
      _recentSessions = _sessionService.getRecentSessions();

      // Find active session
      _activeSession =
          _allSessions
              .where((s) => s.startTime != null && !s.completed)
              .toList()
              .firstOrNull;

      _initialized = true;
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      debugPrint('Error in synchronous initialization: $e');
      // Still mark as initialized to prevent repeated initialization attempts
      _initialized = true;
    }
  }

  // Initialize the provider (async version)
  Future<void> init() async {
    if (_initialized) return;

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _sessionService.init();
      await _loadSessions();

      _initialized = true;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      debugPrint('Error initializing workout session provider: $e');
      // Still mark as initialized to prevent repeated initialization attempts
      _initialized = true;
      notifyListeners();
    }
  }

  // Ensure the service is initialized before any operation
  void _ensureInitialized() {
    if (!_initialized) {
      debugPrint(
        'WorkoutSessionProvider not initialized. Attempting to initialize...',
      );
      // Don't throw exception immediately, try to initialize first
      init();
      // Only throw if we're still not initialized after attempt
      if (!_initialized) {
        throw Exception(
          'WorkoutSessionProvider not initialized. Call init() first.',
        );
      }
    }
  }

  // Ensure the Hive box is initialized
  Future<void> initializeBox() async {
    try {
      await _sessionService.init();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error initializing session box: $e');
    }
  }

  // Load all sessions from the service
  Future<void> _loadSessions() async {
    _allSessions = _sessionService.getAllSessions();
    _recentSessions = _sessionService.getRecentSessions();

    // Check if there's an active session (started but not completed)
    _activeSession =
        _allSessions
            .where((s) => s.startTime != null && !s.completed)
            .toList()
            .firstOrNull;
  }

  // Create a new workout session
  Future<WorkoutSession> createSession(
    String dayId,
    List<String> exercises,
  ) async {
    await _ensureInitializedAsync();

    try {
      final session = WorkoutSession.createFromPlan(dayId, exercises);
      await _sessionService.saveSession(session);
      await _loadSessions();
      notifyListeners();
      return session;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw Exception('Failed to create session: $_error');
    }
  }

  // Ensure provider is initialized asynchronously
  Future<void> _ensureInitializedAsync() async {
    if (!_initialized) {
      await init();
    }
  }

  // Start a workout session
  Future<WorkoutSession> startSession(String sessionId) async {
    await _ensureInitializedAsync();

    try {
      final session = _sessionService.getSessionById(sessionId);
      if (session == null) {
        throw Exception('Session not found');
      }

      _activeSession = await _sessionService.startSession(session);
      await _loadSessions();
      notifyListeners();
      return _activeSession!;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw Exception('Failed to start session: $_error');
    }
  }

  // Start a workout session directly from plan
  Future<WorkoutSession> startSessionFromPlan(
    String dayId,
    List<String> exercises,
  ) async {
    await _ensureInitializedAsync();

    try {
      final session = WorkoutSession.createFromPlan(dayId, exercises);
      _activeSession = await _sessionService.startSession(session);
      await _loadSessions();
      notifyListeners();
      return _activeSession!;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw Exception('Failed to start session: $_error');
    }
  }

  // Complete an exercise in a session
  Future<WorkoutSession> completeExercise(
    String sessionId,
    int exerciseIndex, {
    bool completed = true,
    int? duration,
    String? notes,
  }) async {
    await _ensureInitializedAsync();

    try {
      final updatedSession = await _sessionService.completeExercise(
        sessionId,
        exerciseIndex,
        completed: completed,
        duration: duration,
        notes: notes,
      );

      if (_activeSession?.id == sessionId) {
        _activeSession = updatedSession;
      }

      await _loadSessions();
      notifyListeners();
      return updatedSession;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw Exception('Failed to complete exercise: $_error');
    }
  }

  // Complete a workout session
  Future<WorkoutSession> completeSession(
    String sessionId, {
    String? notes,
  }) async {
    await _ensureInitializedAsync();

    try {
      final updatedSession = await _sessionService.completeSession(
        sessionId,
        notes: notes,
      );

      if (_activeSession?.id == sessionId) {
        _activeSession = null;
      }

      await _loadSessions();
      notifyListeners();
      return updatedSession;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw Exception('Failed to complete session: $_error');
    }
  }

  // Delete a workout session
  Future<void> deleteSession(String sessionId) async {
    await _ensureInitializedAsync();

    try {
      await _sessionService.deleteSession(sessionId);

      if (_activeSession?.id == sessionId) {
        _activeSession = null;
      }

      await _loadSessions();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw Exception('Failed to delete session: $_error');
    }
  }

  // Get all sessions for a specific day
  List<WorkoutSession> getSessionsByDay(String dayId) {
    _ensureInitialized();
    return _allSessions.where((session) => session.dayId == dayId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Get completed workout count
  int get completedWorkoutCount {
    _ensureInitialized();
    return _allSessions.where((session) => session.completed).length;
  }

  // Get average workout duration in minutes
  double get averageWorkoutDurationMinutes {
    _ensureInitialized();
    final completedSessions =
        _allSessions
            .where((s) => s.completed && s.totalDuration != null)
            .toList();

    if (completedSessions.isEmpty) return 0;

    final totalSeconds = completedSessions
        .map((s) => s.totalDuration!)
        .reduce((a, b) => a + b);

    return totalSeconds / completedSessions.length / 60;
  }
}
