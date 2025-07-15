import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:stop_watch_timer/stop_watch_timer.dart';
import 'package:go_router/go_router.dart';
import '../models/workout_session.dart';
import '../providers/workout_session_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_will_pop_scope.dart';

class WorkoutTrackingScreen extends StatefulWidget {
  final String sessionId;

  const WorkoutTrackingScreen({super.key, required this.sessionId});

  @override
  State<WorkoutTrackingScreen> createState() => _WorkoutTrackingScreenState();
}

class _WorkoutTrackingScreenState extends State<WorkoutTrackingScreen> {
  final StopWatchTimer _stopWatchTimer = StopWatchTimer();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final TextEditingController _notesController = TextEditingController();

  WorkoutSession? _session;
  bool _isCompleting = false;
  int _currentExerciseIndex = 0;
  int _exerciseDuration = 0;

  @override
  void initState() {
    super.initState();
    _stopWatchTimer.onStartTimer();

    // Start timer for tracking total workout duration
    _stopWatchTimer.secondTime.listen((value) {
      _exerciseDuration = value;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSession();
    });
  }

  @override
  void dispose() {
    _stopWatchTimer.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // Load the workout session
  Future<void> _loadSession() async {
    final provider = Provider.of<WorkoutSessionProvider>(
      context,
      listen: false,
    );
    final session = provider.allSessions.firstWhere(
      (s) => s.id == widget.sessionId,
      orElse: () => throw Exception('Session not found'),
    );

    setState(() {
      _session = session;
    });

    // If session already has a start time, calculate elapsed time
    if (_session?.startTime != null && _session?.endTime == null) {
      final elapsedSeconds =
          DateTime.now().difference(_session!.startTime!).inSeconds;
      _stopWatchTimer.setPresetSecondTime(elapsedSeconds);
    }
  }

  // Complete the current exercise
  Future<void> _completeExercise(int index, {bool value = true}) async {
    if (_session == null) return;

    final provider = Provider.of<WorkoutSessionProvider>(
      context,
      listen: false,
    );

    try {
      await provider.completeExercise(
        _session!.id,
        index,
        completed: value,
        duration: _exerciseDuration,
        notes: null,
      );

      setState(() {
        _session = provider.allSessions.firstWhere(
          (s) => s.id == widget.sessionId,
        );
        _currentExerciseIndex = index + 1;
        _exerciseDuration = 0;
      });

      _stopWatchTimer.onResetTimer();
      _stopWatchTimer.onStartTimer();

      // Check if all exercises are completed
      final allCompleted = _session!.exercises.every((e) => e.completed);
      if (allCompleted && !_session!.completed) {
        if (!mounted) return;
        _showCompletionDialog();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // Complete the entire workout
  Future<void> _completeWorkout() async {
    if (_session == null) return;

    setState(() {
      _isCompleting = true;
    });

    final provider = Provider.of<WorkoutSessionProvider>(
      context,
      listen: false,
    );

    try {
      await provider.completeSession(
        _session!.id,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      setState(() {
        _isCompleting = false;
      });

      if (mounted) {
        _showCompletionSuccessDialog();
      }
    } catch (e) {
      setState(() {
        _isCompleting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  // Show dialog to confirm workout completion
  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Complete Workout?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Would you like to complete this workout?'),
                const SizedBox(height: 16),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                    hintText: 'How was the workout?',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton.icon(
                onPressed:
                    _isCompleting
                        ? null
                        : () {
                          Navigator.pop(context);
                          _completeWorkout();
                        },
                icon:
                    _isCompleting
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.check),
                label: const Text('Complete'),
              ),
            ],
          ),
    );
  }

  // Show success dialog after workout completion
  void _showCompletionSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  Icons.emoji_events,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text('Workout Complete!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('You completed ${_session?.exercises.length} exercises'),
                const SizedBox(height: 8),
                Text(
                  'Total time: ${_formatDuration(_session?.totalDuration ?? 0)}',
                ),
                const SizedBox(height: 16),
                Icon(
                  Icons.celebration,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.go('/');
                },
                child: const Text('Done'),
              ),
            ],
          ),
    );
  }

  // Format seconds to mm:ss
  String _formatDuration(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout Tracking')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return AppWillPopScope(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/'),
          ),
          title: Text(_session!.dayId, style: const TextStyle(fontSize: 18)),
          titleSpacing: 0,
          toolbarHeight: 48,
          actions: [
            if (!_session!.completed)
              IconButton(
                icon: const Icon(Icons.check),
                tooltip: 'Complete Workout',
                onPressed: () => _showCompletionDialog(),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildTimerSection(),
              Expanded(child: _buildExercisesList()),
            ],
          ),
        ),
      ),
    );
  }

  // Build the timer section
  Widget _buildTimerSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppTheme.gradientLight,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).toInt()),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current Exercise',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withAlpha((0.9 * 255).toInt()),
                    ),
                  ),
                  StreamBuilder<int>(
                    stream: _stopWatchTimer.secondTime,
                    initialData: 0,
                    builder: (context, snap) {
                      final displayTime = StopWatchTimer.getDisplayTime(
                        snap.data! * 1000,
                        hours: false,
                      );
                      return Text(
                        displayTime,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ],
              ),
              StreamBuilder<int>(
                stream: _stopWatchTimer.secondTime,
                initialData: 0,
                builder: (context, snap) {
                  return Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha((0.15 * 255).toInt()),
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: _session!.completionPercentage / 100,
                          backgroundColor: Colors.white.withAlpha(
                            (0.1 * 255).toInt(),
                          ),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          strokeWidth: 5,
                        ),
                        Text(
                          '${_session!.completionPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _session!.completionPercentage / 100,
            backgroundColor: Colors.white.withAlpha((0.2 * 255).toInt()),
            color: Colors.white,
            minHeight: 6,
          ),
          const SizedBox(height: 4),
          Text(
            '${_session!.completedExercisesCount} of ${_session!.exercises.length} exercises completed',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withAlpha((0.9 * 255).toInt()),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  // Build the exercises list
  Widget _buildExercisesList() {
    return ListView.builder(
      key: _listKey,
      padding: const EdgeInsets.all(16),
      itemCount: _session!.exercises.length,
      itemBuilder: (context, index) {
        final exercise = _session!.exercises[index];
        final isCurrentExercise = _currentExerciseIndex == index;

        return Card(
          elevation: isCurrentExercise ? 4 : 1,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side:
                isCurrentExercise
                    ? BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                    : BorderSide.none,
          ),
          child: InkWell(
            onTap:
                exercise.completed
                    ? () => _completeExercise(index, value: false)
                    : () => _completeExercise(index),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  exercise.completed
                      ? Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 20,
                        ),
                      ).animate().scale(duration: 300.ms)
                      : Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color:
                              isCurrentExercise
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color:
                                  isCurrentExercise
                                      ? Colors.white
                                      : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.exercise,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                isCurrentExercise
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                            decoration:
                                exercise.completed
                                    ? TextDecoration.lineThrough
                                    : null,
                          ),
                        ),
                        if (exercise.duration != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Completed in ${_formatDuration(exercise.duration!)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (exercise.completed)
                    IconButton(
                      icon: Icon(Icons.refresh, color: Colors.grey.shade600),
                      tooltip: 'Mark as incomplete',
                      onPressed: () => _completeExercise(index, value: false),
                    )
                  else
                    ElevatedButton(
                      onPressed: () => _completeExercise(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isCurrentExercise
                                ? Theme.of(context).colorScheme.primary
                                : null,
                        foregroundColor:
                            isCurrentExercise ? Colors.white : null,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        isCurrentExercise ? 'Complete' : 'Done',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(
          duration: 300.ms,
          delay: Duration(milliseconds: 100 * index),
        );
      },
    );
  }
}
