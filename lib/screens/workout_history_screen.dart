import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/workout_session.dart';
import '../providers/workout_session_provider.dart';
import '../theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_will_pop_scope.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppWillPopScope(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Workout History'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/'),
          ),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [Tab(text: 'History'), Tab(text: 'Stats')],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [_buildHistoryTab(), _buildStatsTab()],
        ),
      ),
    );
  }

  // Build the history tab
  Widget _buildHistoryTab() {
    return Consumer<WorkoutSessionProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final completedSessions =
            provider.allSessions.where((s) => s.completed).toList()
              ..sort((a, b) => b.date.compareTo(a.date));

        if (completedSessions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.fitness_center,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No completed workouts yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start a workout to see your history',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: completedSessions.length,
          itemBuilder: (context, index) {
            final session = completedSessions[index];
            return _buildHistoryCard(session, index);
          },
        );
      },
    );
  }

  // Build a history card
  Widget _buildHistoryCard(WorkoutSession session, int index) {
    final dateFormat = DateFormat('EEEE, MMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');

    final startTimeStr =
        session.startTime != null
            ? timeFormat.format(session.startTime!)
            : 'Unknown';

    final endTimeStr =
        session.endTime != null
            ? timeFormat.format(session.endTime!)
            : 'Unknown';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppTheme.gradientLight,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(_getWorkoutIcon(session.dayId), color: Colors.white),
          ),
        ),
        title: Text(
          session.dayId,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateFormat.format(session.date)),
            if (session.totalDuration != null)
              Text('Duration: ${_formatDuration(session.totalDuration!)}'),
          ],
        ),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Started: $startTimeStr',
                style: const TextStyle(fontSize: 14),
              ),
              Text('Ended: $endTimeStr', style: const TextStyle(fontSize: 14)),
              const Divider(height: 24),
              const Text(
                'Exercises:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...session.exercises.map((exercise) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Icon(
                        exercise.completed
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: exercise.completed ? Colors.green : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(exercise.exercise)),
                      if (exercise.duration != null)
                        Text(
                          _formatDuration(exercise.duration!),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                );
              }),
              if (session.notes != null && session.notes!.isNotEmpty) ...[
                const Divider(height: 24),
                const Text(
                  'Notes:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  session.notes!,
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    ).animate().fadeIn(
      duration: 300.ms,
      delay: Duration(milliseconds: 100 * index),
    );
  }

  // Build the stats tab
  Widget _buildStatsTab() {
    return Consumer<WorkoutSessionProvider>(
      builder: (context, provider, child) {
        final completedCount = provider.completedWorkoutCount;
        final avgDurationMinutes = provider.averageWorkoutDurationMinutes;
        final streak = provider.currentStreak;
        final durationStats = provider.durationStats;
        final completionsByDay = provider.completionsByDay;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSummaryCard(
              completedCount: completedCount,
              avgDurationMinutes: avgDurationMinutes,
              streak: streak,
            ),
            const SizedBox(height: 24),
            _buildDurationStatsCard(durationStats),
            const SizedBox(height: 24),
            _buildCompletionsByDayCard(completionsByDay),
          ],
        );
      },
    );
  }

  // Build summary card
  Widget _buildSummaryCard({
    required int completedCount,
    required double avgDurationMinutes,
    required int streak,
  }) {
    return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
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
                    const Text(
                      'Your Progress',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn(
                      completedCount.toString(),
                      'Workouts',
                      Icons.fitness_center,
                    ),
                    _buildStatColumn(
                      avgDurationMinutes.toStringAsFixed(1),
                      'Avg Minutes',
                      Icons.timer,
                    ),
                    _buildStatColumn(
                      streak.toString(),
                      'Day Streak',
                      Icons.local_fire_department,
                      color: Colors.orange,
                    ),
                  ],
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms)
        .scale(
          begin: const Offset(0.95, 0.95),
          duration: 400.ms,
          curve: Curves.easeOut,
        );
  }

  // Build stat column
  Widget _buildStatColumn(
    String value,
    String label,
    IconData icon, {
    Color? color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (color ?? Theme.of(context).colorScheme.primary).withAlpha(
              (0.1 * 255).toInt(),
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color ?? Theme.of(context).colorScheme.primary,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // Build duration stats card
  Widget _buildDurationStatsCard(Map<String, int> durationStats) {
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
                  Icons.timer,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Workout Duration',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDurationStatItem(
                  'Average',
                  durationStats['average'] ?? 0,
                ),
                _buildDurationStatItem(
                  'Minimum',
                  durationStats['min'] ?? 0,
                  color: Colors.blue,
                ),
                _buildDurationStatItem(
                  'Maximum',
                  durationStats['max'] ?? 0,
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 200.ms);
  }

  // Build duration stat item
  Widget _buildDurationStatItem(String label, int seconds, {Color? color}) {
    return Column(
      children: [
        Text(
          _formatDuration(seconds),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // Build completions by day card
  Widget _buildCompletionsByDayCard(Map<String, int> completionsByDay) {
    final sortedEntries =
        completionsByDay.entries.toList()..sort((a, b) {
          final aDay = _extractDayNumber(a.key);
          final bDay = _extractDayNumber(b.key);
          return aDay.compareTo(bDay);
        });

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
                  Icons.calendar_month,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Workouts by Day',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...sortedEntries.map(
              (entry) => _buildDayCompletionItem(entry.key, entry.value),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 400.ms);
  }

  // Build day completion item
  Widget _buildDayCompletionItem(String day, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withAlpha((0.1 * 255).toInt()),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                _getWorkoutIcon(day),
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              day,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Extract day number from day string
  int _extractDayNumber(String day) {
    // Expected format: "Day X"
    final match = RegExp(r'Day (\d+)').firstMatch(day);
    if (match != null && match.groupCount >= 1) {
      return int.tryParse(match.group(1) ?? '0') ?? 0;
    }
    return 0;
  }

  // Get icon for workout day
  IconData _getWorkoutIcon(String day) {
    if (day.contains('Rest')) {
      return Icons.hotel;
    }

    // Day 1 is usually strength, Day 2 is cardio, etc.
    if (day.contains('1')) {
      return Icons.fitness_center;
    } else if (day.contains('2')) {
      return Icons.directions_run;
    } else if (day.contains('3')) {
      return Icons.self_improvement;
    } else if (day.contains('4')) {
      return Icons.sports_gymnastics;
    } else if (day.contains('5')) {
      return Icons.hiking;
    } else if (day.contains('6')) {
      return Icons.sports_martial_arts;
    } else if (day.contains('7')) {
      return Icons.pool;
    }

    return Icons.fitness_center;
  }

  // Format seconds to mm:ss
  String _formatDuration(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
