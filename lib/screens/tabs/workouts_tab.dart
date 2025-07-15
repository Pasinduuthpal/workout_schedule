import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../providers/workout_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/workout_session_provider.dart';
import '../../models/workout_plan.dart';
import '../../models/workout_session.dart';
// import '../../theme/app_theme.dart';

class WorkoutsTab extends StatefulWidget {
  const WorkoutsTab({super.key});

  @override
  State<WorkoutsTab> createState() => _WorkoutsTabState();
}

class _WorkoutsTabState extends State<WorkoutsTab> {
  @override
  void initState() {
    super.initState();
    // Generate a workout plan if none exists yet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final workoutProvider = Provider.of<WorkoutProvider>(
        context,
        listen: false,
      );
      final settingsProvider = Provider.of<SettingsProvider>(
        context,
        listen: false,
      );

      if (workoutProvider.workoutPlan == null &&
          settingsProvider.userProfile != null) {
        workoutProvider.generateWorkoutPlan(settingsProvider.userProfile!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text(
                  'Creating your workout plan...',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tailoring exercises to your profile',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms);
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                  size: 64,
                ).animate().scale(duration: 400.ms),
                const SizedBox(height: 16),
                Text(
                  'Error: ${provider.error}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    final userProfile =
                        Provider.of<SettingsProvider>(
                          context,
                          listen: false,
                        ).userProfile;
                    if (userProfile != null) {
                      provider.generateWorkoutPlan(userProfile);
                    }
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 300.ms),
          );
        }

        final workoutPlan = provider.workoutPlan;
        if (workoutPlan == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.fitness_center,
                  color: Colors.grey.shade400,
                  size: 64,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No workout plan available',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the button below to generate one',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    final userProfile =
                        Provider.of<SettingsProvider>(
                          context,
                          listen: false,
                        ).userProfile;
                    if (userProfile != null) {
                      provider.generateWorkoutPlan(userProfile);
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Generate Workout Plan'),
                ),
              ],
            ).animate().fadeIn(duration: 300.ms),
          );
        }

        return _buildWorkoutPlanView(workoutPlan, provider);
      },
    );
  }

  Widget _buildWorkoutPlanView(
    WorkoutPlan workoutPlan,
    WorkoutProvider provider,
  ) {
    final userProfile =
        Provider.of<SettingsProvider>(context, listen: false).userProfile;
    final sessionProvider = Provider.of<WorkoutSessionProvider>(context);

    // Check if there's an active session
    final activeSession = sessionProvider.activeSession;

    // Safely access stats to prevent errors
    int completedCount = 0;
    int streak = 0;

    try {
      // Initialize the session provider box first to prevent late initialization error
      sessionProvider.initializeBox();
      completedCount = sessionProvider.completedWorkoutCount;
      streak = sessionProvider.currentStreak;
    } catch (e) {
      // Ignore errors when accessing provider stats during initialization
      debugPrint('Stats error: $e');
    }

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(
                  userProfile?.name ?? 'Your',
                  completedCount,
                  streak,
                ),

                // Show active session banner if there's one
                if (activeSession != null)
                  _buildActiveSessionBanner(activeSession),

                const SizedBox(height: 24),
                ...workoutPlan.plan.entries.map((entry) {
                  return _buildDayCard(entry.key, entry.value);
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSessionBanner(WorkoutSession session) {
    // Calculate time elapsed since session started
    String timeElapsed = "In progress";
    if (session.startTime != null) {
      final difference = DateTime.now().difference(session.startTime!);
      if (difference.inHours > 0) {
        timeElapsed = "${difference.inHours}h ${difference.inMinutes % 60}m";
      } else {
        timeElapsed = "${difference.inMinutes}m ${difference.inSeconds % 60}s";
      }
    }

    return Container(
          margin: const EdgeInsets.only(top: 16, bottom: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade700, Colors.green.shade500],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withAlpha((0.3 * 255).toInt()),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => context.go('/workout/${session.id}'),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha((0.2 * 255).toInt()),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 30,
                              )
                              .animate(
                                onPlay: (controller) => controller.repeat(),
                              )
                              .scale(
                                duration: 1000.ms,
                                begin: const Offset(1.0, 1.0),
                                end: const Offset(1.2, 1.2),
                                curve: Curves.easeInOut,
                              )
                              .then()
                              .scale(
                                duration: 1000.ms,
                                begin: const Offset(1.2, 1.2),
                                end: const Offset(1.0, 1.0),
                                curve: Curves.easeInOut,
                              ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Active Workout',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    session.dayId,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white.withAlpha(
                                        (0.9 * 255).toInt(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(
                                        (0.2 * 255).toInt(),
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      timeElapsed,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withAlpha(
                                          (0.9 * 255).toInt(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(
                            'Continue',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Completion:',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withAlpha(
                                  (0.9 * 255).toInt(),
                                ),
                              ),
                            ),
                            Text(
                              '${session.completionPercentage.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Stack(
                          children: [
                            // Background
                            Container(
                              height: 10,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(
                                  (0.2 * 255).toInt(),
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            // Progress
                            Container(
                                  height: 10,
                                  width:
                                      session.completionPercentage /
                                      100 *
                                      MediaQuery.of(context).size.width *
                                      0.8,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                )
                                .animate(
                                  onPlay: (controller) => controller.repeat(),
                                )
                                .shimmer(
                                  duration: 2000.ms,
                                  color: Colors.green.shade200.withAlpha(
                                    (0.7 * 255).toInt(),
                                  ),
                                ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .animate()
        .slideY(
          begin: -1.0,
          end: 0.0,
          duration: 500.ms,
          curve: Curves.easeOutQuint,
        )
        .then()
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(
          duration: 3000.ms,
          color: Colors.green.shade300.withAlpha((0.3 * 255).toInt()),
        );
  }

  Widget _buildHeader(String name, int completedCount, int streak) {
    final workoutPlan = Provider.of<WorkoutProvider>(context).workoutPlan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
              '$name\'s Workout Plan',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            )
            .animate()
            .fadeIn(duration: 400.ms)
            .slideX(
              begin: -0.2,
              end: 0.0,
              duration: 400.ms,
              curve: Curves.easeOutQuad,
            ),
        const SizedBox(height: 8),
        Text(
          'Personalized workout schedule for ${workoutPlan?.plan.length ?? 0} days',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
        const SizedBox(height: 20),

        // Summary card with stats and history button
        _buildSummaryCard(
          completedCount,
          streak,
        ).animate().fadeIn(duration: 400.ms, delay: 150.ms),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(
                  context,
                ).colorScheme.primary.withAlpha((0.1 * 255).toInt()),
                Theme.of(
                  context,
                ).colorScheme.primary.withAlpha((0.05 * 255).toInt()),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.primary.withAlpha((0.2 * 255).toInt()),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Exercises are tailored to your fitness level, goals, and available equipment',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
      ],
    );
  }

  Widget _buildSummaryCard(int completedCount, int streak) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Your Progress',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Completed workouts
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.done_all,
                    value: '$completedCount',
                    label: 'Workouts Completed',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                // Streak
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.local_fire_department,
                    value: '$streak',
                    label: 'Day Streak',
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // History button
            ElevatedButton.icon(
              onPressed: () => context.go('/history'),
              icon: const Icon(Icons.history),
              label: const Text('View Workout History'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withAlpha((0.15 * 255).toInt()),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDayCard(String day, List<String> exercises) {
    final dayNumber = int.tryParse(day.split(' ')[1]) ?? 1;
    final animationDelay = 300 + (dayNumber * 100);
    final sessionProvider = Provider.of<WorkoutSessionProvider>(context);

    // Get recent sessions for this day
    List<WorkoutSession> daySessions = [];
    WorkoutSession? latestSession;

    try {
      daySessions = sessionProvider.getSessionsByDay(day);
      latestSession = daySessions.isNotEmpty ? daySessions.first : null;
    } catch (e) {
      // Ignore errors when accessing provider methods during initialization
    }

    // Get appropriate gradient colors based on day number
    List<Color> gradientColors = _getDayGradient(dayNumber);

    return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  gradientColors[0].withAlpha((0.05 * 255).toInt()),
                  gradientColors[1].withAlpha((0.05 * 255).toInt()),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Day header with gradient background
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((0.2 * 255).toInt()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getDayIcon(day),
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              day,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            if (latestSession != null)
                              Text(
                                'Last completed: ${_formatDate(latestSession.date)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withAlpha(
                                    (0.9 * 255).toInt(),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _startWorkout(day, exercises),
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: gradientColors[0].withAlpha(
                            (0.8 * 255).toInt(),
                          ),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Exercise list
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...exercises.asMap().entries.map((entry) {
                        final index = entry.key;
                        final exercise = entry.value;
                        return _buildExerciseItem(exercise, index, dayNumber);
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: Duration(milliseconds: animationDelay))
        .slideY(
          begin: 0.2,
          end: 0,
          duration: 400.ms,
          delay: Duration(milliseconds: animationDelay),
          curve: Curves.easeOutQuad,
        );
  }

  Widget _buildExerciseItem(String exercise, int index, int dayNumber) {
    // Parse the exercise text to separate name and sets/reps
    final parts = exercise.split(':');
    final name = parts[0].trim();
    final instruction = parts.length > 1 ? parts[1].trim() : '';

    // Get colors based on day number for visual consistency
    List<Color> gradientColors = _getDayGradient(dayNumber);
    Color baseColor = gradientColors[0];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: baseColor.withAlpha((0.15 * 255).toInt()),
              shape: BoxShape.circle,
              border: Border.all(
                color: baseColor.withAlpha((0.3 * 255).toInt()),
                width: 1.5,
              ),
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: baseColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (instruction.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 6.0),
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: baseColor.withAlpha((0.07 * 255).toInt()),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: baseColor.withAlpha((0.15 * 255).toInt()),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      instruction,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      duration: 400.ms,
      delay: Duration(milliseconds: 400 + (index * 100)),
    );
  }

  // Helper method to get gradient colors based on day number
  List<Color> _getDayGradient(int dayNumber) {
    switch (dayNumber % 7) {
      case 1:
        return [Colors.blue.shade600, Colors.blue.shade400];
      case 2:
        return [Colors.purple.shade600, Colors.purple.shade400];
      case 3:
        return [Colors.green.shade600, Colors.green.shade400];
      case 4:
        return [Colors.orange.shade600, Colors.orange.shade400];
      case 5:
        return [Colors.red.shade600, Colors.red.shade400];
      case 6:
        return [Colors.teal.shade600, Colors.teal.shade400];
      case 0: // For day 7, which would be % 7 = 0
        return [Colors.indigo.shade600, Colors.indigo.shade400];
      default:
        return [
          Theme.of(context).colorScheme.primary,
          Theme.of(context).colorScheme.primary.withAlpha((0.7 * 255).toInt()),
        ];
    }
  }

  // Start a workout session
  Future<void> _startWorkout(String dayId, List<String> exercises) async {
    try {
      final sessionProvider = Provider.of<WorkoutSessionProvider>(
        context,
        listen: false,
      );

      // Check if there's an active session
      if (sessionProvider.activeSession != null) {
        final continueActive = await _showActiveSessionDialog();
        if (!continueActive) return;
      }

      // Start a new session
      final session = await sessionProvider.startSessionFromPlan(
        dayId,
        exercises,
      );

      if (!mounted) return;
      context.go('/workout/${session.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error starting workout: $e')));
    }
  }

  // Show dialog if there's an active session already
  Future<bool> _showActiveSessionDialog() async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Active Workout'),
                content: const Text(
                  'You already have an active workout session. Do you want to continue the active session or start a new one?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final sessionProvider =
                          Provider.of<WorkoutSessionProvider>(
                            context,
                            listen: false,
                          );
                      final session = sessionProvider.activeSession;
                      Navigator.pop(context, true);
                      if (session != null) {
                        context.go('/workout/${session.id}');
                      }
                    },
                    child: const Text('Continue Active'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    child: const Text('Start New'),
                  ),
                ],
              ),
        ) ??
        false;
  }

  // Format date to a readable string
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }

  // Helper method to determine icon based on day
  IconData _getDayIcon(String day) {
    if (day.contains('Rest')) {
      return Icons.weekend;
    }

    if (day.contains('1')) {
      return Icons.looks_one;
    } else if (day.contains('2')) {
      return Icons.looks_two;
    } else if (day.contains('3')) {
      return Icons.looks_3;
    } else if (day.contains('4')) {
      return Icons.looks_4;
    } else if (day.contains('5')) {
      return Icons.looks_5;
    } else if (day.contains('6')) {
      return Icons.looks_6;
    } else if (day.contains('7')) {
      return Icons.format_list_numbered;
    }

    return Icons.fitness_center;
  }
}
