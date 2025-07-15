import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/weight_entry.dart';

class WeightService {
  static const String _boxName = 'weight_entries';
  late Box<WeightEntry> _box;

  // Initialize Hive and open box
  Future<Box<WeightEntry>> _openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<WeightEntry>(_boxName);
    }
    return Hive.box<WeightEntry>(_boxName);
  }

  // Initialize the service
  Future<void> init() async {
    // Skip Hive initialization as it's already done in main.dart
    _box = await _openBox();
  }

  // Add a new weight entry
  Future<void> addWeightEntry(WeightEntry entry) async {
    await _box.add(entry);
  }

  // Get all weight entries
  Future<List<WeightEntry>> getAllEntries() async {
    return _box.values.toList();
  }

  // Get weight entries sorted by date (newest first)
  Future<List<WeightEntry>> getEntriesSortedByDate() async {
    final entries = await getAllEntries();
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  // Delete a weight entry
  Future<void> deleteEntry(int index) async {
    await _box.deleteAt(index);
  }

  // Update a weight entry
  Future<void> updateEntry(int index, WeightEntry updatedEntry) async {
    await _box.putAt(index, updatedEntry);
  }

  // Clear all weight entries
  Future<void> clearAllEntries() async {
    await _box.clear();
  }

  // Get the latest weight entry
  Future<WeightEntry?> getLatestEntry() async {
    final entries = await getEntriesSortedByDate();
    return entries.isNotEmpty ? entries.first : null;
  }
}
