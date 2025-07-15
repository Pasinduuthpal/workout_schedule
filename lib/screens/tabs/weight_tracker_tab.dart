import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/weight_provider.dart';
import '../../models/weight_entry.dart';
// import '../../theme/app_theme.dart';

class WeightTrackerTab extends StatefulWidget {
  const WeightTrackerTab({super.key});

  // Static method to show the add weight entry dialog from anywhere
  static void showAddEntryDialog(BuildContext context) {
    final TextEditingController weightController = TextEditingController();
    final TextEditingController noteController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              // Function to select date
              Future<void> selectDate() async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.light(
                          primary: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null && picked != selectedDate) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              }

              // Form widget for entry
              Widget buildEntryForm() {
                return Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: weightController,
                          decoration: InputDecoration(
                            labelText: 'Weight (kg)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.monitor_weight),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your weight';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                            return null;
                          },
                        ).animate().fadeIn(duration: 300.ms),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: selectDate,
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Date',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.calendar_today),
                                hintText: DateFormat(
                                  'MMM d, yyyy',
                                ).format(selectedDate),
                              ),
                              controller: TextEditingController(
                                text: DateFormat(
                                  'MMM d, yyyy',
                                ).format(selectedDate),
                              ),
                            ),
                          ),
                        ).animate().fadeIn(duration: 300.ms, delay: 100.ms),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: noteController,
                          decoration: InputDecoration(
                            labelText: 'Note (optional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.note),
                            hintText: 'e.g., After morning workout',
                          ),
                          maxLines: 2,
                        ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
                      ],
                    ),
                  ),
                );
              }

              return AlertDialog(
                title: Row(
                  children: [
                    Icon(
                      Icons.add_circle,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text('Add Weight Entry'),
                  ],
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                content: buildEntryForm(),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        final weight = double.parse(weightController.text);
                        final note =
                            noteController.text.isEmpty
                                ? null
                                : noteController.text;

                        Provider.of<WeightProvider>(
                          context,
                          listen: false,
                        ).addEntry(weight, selectedDate, note: note);

                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text('Save'),
                  ),
                ],
              );
            },
          ),
    );
  }

  @override
  State<WeightTrackerTab> createState() => _WeightTrackerTabState();
}

class _WeightTrackerTabState extends State<WeightTrackerTab> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Initialize the weight provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeightProvider>(context, listen: false).init();
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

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
                  'Loading your weight data...',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms);
        }

        return SafeArea(
          child: Stack(
            children: [
              provider.entries.isEmpty
                  ? _buildEmptyState()
                  : _buildEntriesList(provider),

              Positioned(
                bottom: 16,
                right: 16,
                child: FloatingActionButton(
                  onPressed: () => WeightTrackerTab.showAddEntryDialog(context),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.add),
                ).animate().scale(
                  duration: 400.ms,
                  curve: Curves.elasticOut,
                  delay: 300.ms,
                ),
              ),
            ],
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
            Icons.monitor_weight_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ).animate().scale(
            begin: const Offset(0.5, 0.5),
            end: const Offset(1.0, 1.0),
            duration: 600.ms,
            curve: Curves.elasticOut,
          ),
          const SizedBox(height: 16),
          Text(
            'No weight entries yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add your first entry',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildEntriesList(WeightProvider provider) {
    return Column(
      children: [
        // Weight trend summary
        if (provider.entries.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _buildWeightTrend(
              provider,
            ).animate().fadeIn(duration: 500.ms),
          ),

        // Entries list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: provider.entries.length,
            itemBuilder: (context, index) {
              final entry = provider.entries[index];
              return _buildEntryCard(entry, index, provider);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeightTrend(WeightProvider provider) {
    final entries = provider.entries;
    if (entries.length < 2) return const SizedBox.shrink();

    final currentWeight = entries.first.weight;
    final previousWeight = entries[1].weight;
    final weightChange = currentWeight - previousWeight;
    final isGain = weightChange > 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withAlpha(179),
            Theme.of(context).colorScheme.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withAlpha(77),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isGain ? Icons.arrow_upward : Icons.arrow_downward,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Last change',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                '${isGain ? '+' : ''}${weightChange.toStringAsFixed(1)} kg',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Current',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                '${currentWeight.toStringAsFixed(1)} kg',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(
    WeightEntry entry,
    int index,
    WeightProvider provider,
  ) {
    final dateFormat = DateFormat('MMM d, yyyy');

    // Calculate weight change if not the last entry
    String? changeText;
    if (index < provider.entries.length - 1) {
      final nextEntry = provider.entries[index + 1];
      final change = entry.weight - nextEntry.weight;
      final isGain = change > 0;
      changeText = '${isGain ? '+' : ''}${change.toStringAsFixed(1)} kg';
    }

    return Dismissible(
          key: Key('weight-entry-$index'),
          background: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          direction: DismissDirection.endToStart,
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Delete Entry'),
                  content: const Text(
                    'Are you sure you want to delete this entry?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Delete'),
                    ),
                  ],
                );
              },
            );
          },
          onDismissed: (direction) {
            provider.deleteEntry(index);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Entry deleted'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(
                                context,
                              ).colorScheme.primary.withAlpha(179),
                              Theme.of(context).colorScheme.primary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.monitor_weight,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${entry.weight} kg',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (changeText != null) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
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
                                      changeText,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            changeText.startsWith('+')
                                                ? Colors.red
                                                : Colors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(entry.date),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed:
                            () => _showEditEntryDialog(context, entry, index),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                  if (entry.note != null && entry.note!.isNotEmpty) ...[
                    const Divider(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.notes,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.note!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade800,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: Duration(milliseconds: 100 * index))
        .slideY(
          begin: 0.2,
          end: 0,
          duration: 400.ms,
          delay: Duration(milliseconds: 100 * index),
          curve: Curves.easeOutQuad,
        );
  }

  Future<void> _showEditEntryDialog(
    BuildContext context,
    WeightEntry entry,
    int index,
  ) async {
    // Pre-fill form with entry data
    _weightController.text = entry.weight.toString();
    _noteController.text = entry.note ?? '';
    _selectedDate = entry.date;

    return showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (dialogContext, setState) {
              // Local date selection function
              Future<void> selectDate() async {
                final DateTime? picked = await showDatePicker(
                  context: dialogContext,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.light(
                          primary: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null && picked != _selectedDate) {
                  setState(() {
                    _selectedDate = picked;
                  });
                }
              }

              // Build the form for the dialog
              Widget buildEditForm() {
                return Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: _weightController,
                          decoration: InputDecoration(
                            labelText: 'Weight (kg)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.monitor_weight),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your weight';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                            return null;
                          },
                        ).animate().fadeIn(duration: 300.ms),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: selectDate,
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'Date',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.calendar_today),
                                hintText: DateFormat(
                                  'MMM d, yyyy',
                                ).format(_selectedDate),
                              ),
                              controller: TextEditingController(
                                text: DateFormat(
                                  'MMM d, yyyy',
                                ).format(_selectedDate),
                              ),
                            ),
                          ),
                        ).animate().fadeIn(duration: 300.ms, delay: 100.ms),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _noteController,
                          decoration: InputDecoration(
                            labelText: 'Note (optional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.note),
                            hintText: 'e.g., After morning workout',
                          ),
                          maxLines: 2,
                        ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
                      ],
                    ),
                  ),
                );
              }

              return AlertDialog(
                title: Row(
                  children: [
                    Icon(
                      Icons.edit,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text('Edit Weight Entry'),
                  ],
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                content: buildEditForm(),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        final weight = double.parse(_weightController.text);
                        final note =
                            _noteController.text.isEmpty
                                ? null
                                : _noteController.text;

                        Provider.of<WeightProvider>(
                          context,
                          listen: false,
                        ).updateEntry(index, weight, _selectedDate, note: note);

                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text('Update'),
                  ),
                ],
              );
            },
          ),
    );
  }
}
