import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/weight_provider.dart';
import '../../models/weight_entry.dart';
// import '../../theme/app_theme.dart';

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<WeightProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text(
                  'Loading your progress data...',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms);
        }

        if (provider.entries.isEmpty) {
          return _buildEmptyState();
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsSummary(provider),
                const SizedBox(height: 24),
                _buildWeightChart(provider.entries),
                const SizedBox(height: 24),
                Text(
                      'Last 7 Days',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 800.ms)
                    .slideX(
                      begin: -0.2,
                      end: 0.0,
                      duration: 400.ms,
                      curve: Curves.easeOutQuad,
                    ),
                const SizedBox(height: 12),
                _buildRecentEntries(provider.entries),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 80,
            color: Colors.grey.shade400,
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: 16),
          Text(
            'No Data to Show',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Add weight entries to see progress',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildStatsSummary(WeightProvider provider) {
    final entries = provider.entries;
    if (entries.isEmpty) return Container();

    double currentWeight = entries.first.weight;

    // Calculate stats from last 30 days if data is available
    List<WeightEntry> recentEntries =
        entries
            .where(
              (entry) => entry.date.isAfter(
                DateTime.now().subtract(const Duration(days: 30)),
              ),
            )
            .toList();

    // Find earliest weight in the last 30 days (or first entry if less than 30 days of data)
    double startWeight =
        recentEntries.isNotEmpty
            ? recentEntries.last.weight
            : entries.last.weight;

    // Calculate change
    double weightChange = currentWeight - startWeight;
    bool isGain = weightChange >= 0;

    // Find min and max values
    entries.sort((a, b) => a.weight.compareTo(b.weight));
    double minWeight = entries.first.weight;
    double maxWeight = entries.last.weight;

    return Builder(
      builder: (context) {
        return Card(
              elevation: 4,
              shadowColor: Theme.of(
                context,
              ).colorScheme.primary.withAlpha((0.2 * 255).toInt()),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(
                        context,
                      ).colorScheme.primary.withAlpha((0.05 * 255).toInt()),
                      Theme.of(
                        context,
                      ).colorScheme.primary.withAlpha((0.15 * 255).toInt()),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.insights,
                          color: Theme.of(context).colorScheme.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Weight Summary',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          'Current',
                          '${currentWeight.toStringAsFixed(1)} kg',
                          Icons.monitor_weight,
                          delay: 0,
                        ),
                        _buildStatItem(
                          '30 Day Change',
                          '${weightChange.abs().toStringAsFixed(1)} kg',
                          isGain ? Icons.arrow_upward : Icons.arrow_downward,
                          color: isGain ? Colors.red : Colors.green,
                          delay: 100,
                        ),
                        _buildStatItem(
                          'Range',
                          '${minWeight.toStringAsFixed(1)} - ${maxWeight.toStringAsFixed(1)}',
                          Icons.swap_vert,
                          delay: 200,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 500.ms)
            .scale(duration: 500.ms, curve: Curves.easeOutQuad);
      },
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon, {
    Color? color,
    int delay = 0,
  }) {
    return Builder(
      builder: (context) {
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (color ?? Theme.of(context).colorScheme.primary)
                    .withAlpha((0.1 * 255).toInt()),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color ?? Theme.of(context).colorScheme.primary,
                size: 24,
              ),
            ).animate().fadeIn(
              duration: 400.ms,
              delay: Duration(milliseconds: delay),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ).animate().fadeIn(
              duration: 400.ms,
              delay: Duration(milliseconds: delay + 100),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ).animate().fadeIn(
              duration: 400.ms,
              delay: Duration(milliseconds: delay + 200),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeightChart(List<WeightEntry> entries) {
    // Sort entries by date (oldest to newest)
    final sortedEntries = List<WeightEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));

    // Get min and max weight with padding for the chart
    double? minY, maxY;
    if (sortedEntries.isNotEmpty) {
      final weights = sortedEntries.map((e) => e.weight).toList();
      weights.sort();
      minY = weights.first - 1;
      maxY = weights.last + 1;
    }

    // Only show last 30 entries maximum for readability
    final chartEntries =
        sortedEntries.length > 30
            ? sortedEntries.sublist(sortedEntries.length - 30)
            : sortedEntries;

    return Builder(
      builder: (context) {
        return Card(
              elevation: 4,
              shadowColor: Theme.of(
                context,
              ).colorScheme.primary.withAlpha((0.2 * 255).toInt()),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.show_chart,
                          color: Theme.of(context).colorScheme.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Weight Trend',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms, delay: 300.ms),
                    const SizedBox(height: 20),
                    Container(
                      height: 250,
                      padding: const EdgeInsets.only(right: 16, bottom: 16),
                      child:
                          chartEntries.length < 2
                              ? Center(
                                child: Text(
                                  'Need at least 2 entries to show chart',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                              : LineChart(
                                LineChartData(
                                  minY: minY,
                                  maxY: maxY,
                                  gridData: FlGridData(
                                    show: true,
                                    drawVerticalLine: false,
                                    horizontalInterval: 1,
                                    getDrawingHorizontalLine: (value) {
                                      return FlLine(
                                        color: Colors.grey.shade300,
                                        strokeWidth: 1,
                                      );
                                    },
                                  ),
                                  titlesData: FlTitlesData(
                                    show: true,
                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          if (value < 0 ||
                                              value >= chartEntries.length ||
                                              value % 5 != 0) {
                                            return const SizedBox.shrink();
                                          }
                                          final date =
                                              chartEntries[value.toInt()].date;
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8.0,
                                            ),
                                            child: Text(
                                              DateFormat('MMM d').format(date),
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey.shade600,
                                              ),
                                            ),
                                          );
                                        },
                                        reservedSize: 30,
                                      ),
                                    ),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        interval: 1,
                                        getTitlesWidget: (value, meta) {
                                          return Text(
                                            value.toStringAsFixed(0),
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey.shade600,
                                            ),
                                          );
                                        },
                                        reservedSize: 30,
                                      ),
                                    ),
                                  ),
                                  borderData: FlBorderData(
                                    show: true,
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: List.generate(
                                        chartEntries.length,
                                        (index) => FlSpot(
                                          index.toDouble(),
                                          chartEntries[index].weight,
                                        ),
                                      ),
                                      isCurved: true,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      barWidth: 3,
                                      dotData: FlDotData(
                                        show: true,
                                        getDotPainter: (
                                          spot,
                                          percent,
                                          barData,
                                          index,
                                        ) {
                                          return FlDotCirclePainter(
                                            radius: 4,
                                            color:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.primary,
                                            strokeWidth: 2,
                                            strokeColor: Colors.white,
                                          );
                                        },
                                      ),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withAlpha((0.2 * 255).toInt()),
                                        gradient: LinearGradient(
                                          colors: [
                                            Theme.of(context)
                                                .colorScheme
                                                .primary
                                                .withAlpha((0.4 * 255).toInt()),
                                            Theme.of(context)
                                                .colorScheme
                                                .primary
                                                .withAlpha((0.1 * 255).toInt()),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(
                                duration: 800.ms,
                                delay: 500.ms,
                              ),
                    ),
                  ],
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 500.ms, delay: 200.ms)
            .scale(duration: 500.ms, curve: Curves.easeOutQuad);
      },
    );
  }

  Widget _buildRecentEntries(List<WeightEntry> allEntries) {
    // Get last 7 entries
    final entries = allEntries.take(7).toList();
    final dateFormat = DateFormat('MMM d, yyyy');

    return Builder(
      builder: (context) {
        return Card(
              elevation: 3,
              shadowColor: Theme.of(
                context,
              ).colorScheme.primary.withAlpha((0.2 * 255).toInt()),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: entries.length,
                separatorBuilder:
                    (context, index) => Divider(
                      height: 1,
                      color: Colors.grey.shade200,
                      indent: 16,
                      endIndent: 16,
                    ),
                itemBuilder: (context, index) {
                  final entry = entries[index];

                  // Calculate change if not the first entry
                  String? changeText;
                  if (index < entries.length - 1) {
                    final change = entry.weight - entries[index + 1].weight;
                    changeText =
                        change >= 0
                            ? '+${change.toStringAsFixed(1)}'
                            : change.toStringAsFixed(1);
                  }

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primary.withAlpha((0.1 * 255).toInt()),
                      radius: 22,
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      '${entry.weight} kg',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateFormat.format(entry.date),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (entry.note != null && entry.note!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              entry.note!,
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                    trailing:
                        changeText != null
                            ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    changeText.startsWith('+')
                                        ? Colors.red.withAlpha(
                                          (0.1 * 255).toInt(),
                                        )
                                        : Colors.green.withAlpha(
                                          (0.1 * 255).toInt(),
                                        ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$changeText kg',
                                style: TextStyle(
                                  color:
                                      changeText.startsWith('+')
                                          ? Colors.red
                                          : Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                            : null,
                  );
                },
              ),
            )
            .animate()
            .fadeIn(duration: 500.ms, delay: 1000.ms)
            .slideY(
              begin: 0.2,
              end: 0,
              duration: 500.ms,
              delay: 1000.ms,
              curve: Curves.easeOutQuad,
            );
      },
    );
  }
}
