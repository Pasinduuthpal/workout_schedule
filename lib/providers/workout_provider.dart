import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../models/workout_plan.dart';
import '../services/workout_plan_service.dart';

class WorkoutProvider with ChangeNotifier {
  final WorkoutPlanService _workoutPlanService = WorkoutPlanService();

  WorkoutPlan? _workoutPlan;
  bool _isLoading = false;
  String? _error;

  WorkoutPlan? get workoutPlan => _workoutPlan;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> generateWorkoutPlan(UserProfile profile) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _workoutPlan = await _workoutPlanService.generateWorkoutPlan(profile);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }
}
