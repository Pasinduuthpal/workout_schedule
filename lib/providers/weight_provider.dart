import 'package:flutter/foundation.dart';
import '../models/weight_entry.dart';
import '../services/weight_service.dart';

class WeightProvider with ChangeNotifier {
  final WeightService _weightService;

  List<WeightEntry> _entries = [];
  bool _isLoading = true;
  String? _error;

  // Constructor that accepts a WeightService
  WeightProvider({required WeightService weightService})
    : _weightService = weightService {
    init();
  }

  List<WeightEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  WeightEntry? get latestEntry => _entries.isNotEmpty ? _entries.first : null;

  // Initialize provider and load data
  Future<void> init() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _loadEntries();

      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  // Load all weight entries
  Future<void> _loadEntries() async {
    try {
      _entries = await _weightService.getEntriesSortedByDate();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load weight entries: $e';
      notifyListeners();
    }
  }

  // Add a new weight entry
  Future<void> addEntry(double weight, DateTime date, {String? note}) async {
    try {
      final entry = WeightEntry(date: date, weight: weight, note: note);
      await _weightService.addWeightEntry(entry);
      await _loadEntries();
    } catch (e) {
      _error = 'Failed to add weight entry: $e';
      notifyListeners();
    }
  }

  // Delete a weight entry
  Future<void> deleteEntry(int index) async {
    try {
      await _weightService.deleteEntry(index);
      await _loadEntries();
    } catch (e) {
      _error = 'Failed to delete weight entry: $e';
      notifyListeners();
    }
  }

  // Update a weight entry
  Future<void> updateEntry(
    int index,
    double weight,
    DateTime date, {
    String? note,
  }) async {
    try {
      final updatedEntry = WeightEntry(date: date, weight: weight, note: note);
      await _weightService.updateEntry(index, updatedEntry);
      await _loadEntries();
    } catch (e) {
      _error = 'Failed to update weight entry: $e';
      notifyListeners();
    }
  }

  // Clear all weight entries
  Future<void> clearAllEntries() async {
    try {
      await _weightService.clearAllEntries();
      _entries = [];
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear weight entries: $e';
      notifyListeners();
    }
  }
}
