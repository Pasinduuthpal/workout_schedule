import '../models/user_profile.dart';
import '../models/workout_plan.dart';

class WorkoutPlanService {
  // Dictionary of exercise categories
  final Map<String, List<Map<String, dynamic>>> _exerciseDatabase = {
    'cardio': [
      {
        'name': 'Jogging',
        'beginner': '15 minutes',
        'intermediate': '25 minutes',
        'advanced': '35 minutes',
        'gender_focus': 'any',
      },
      {
        'name': 'Brisk Walking',
        'beginner': '20 minutes',
        'intermediate': '30 minutes',
        'advanced': '45 minutes',
        'gender_focus': 'any',
      },
      {
        'name': 'Jumping Jacks',
        'beginner': '2 sets of 15',
        'intermediate': '3 sets of 20',
        'advanced': '4 sets of 25',
        'gender_focus': 'any',
      },
      {
        'name': 'High Knees',
        'beginner': '2 sets of 20 seconds',
        'intermediate': '3 sets of 30 seconds',
        'advanced': '3 sets of 45 seconds',
        'gender_focus': 'any',
      },
      {
        'name': 'Jump Rope',
        'beginner': '5 minutes',
        'intermediate': '10 minutes',
        'advanced': '15 minutes',
        'gender_focus': 'any',
      },
      {
        'name': 'HIIT Intervals',
        'beginner': '5 minutes',
        'intermediate': '10 minutes',
        'advanced': '15 minutes',
        'gender_focus': 'male',
      },
      {
        'name': 'Dance Cardio',
        'beginner': '10 minutes',
        'intermediate': '20 minutes',
        'advanced': '30 minutes',
        'gender_focus': 'female',
      },
    ],
    'strength_bodyweight': [
      {
        'name': 'Push-ups',
        'beginner': '2 sets of 5-8',
        'intermediate': '3 sets of 8-12',
        'advanced': '4 sets of 12-15',
        'gender_focus': 'male',
      },
      {
        'name': 'Modified Push-ups',
        'beginner': '2 sets of 5-8',
        'intermediate': '3 sets of 8-12',
        'advanced': '4 sets of 12-15',
        'gender_focus': 'female',
      },
      {
        'name': 'Squats',
        'beginner': '2 sets of 10',
        'intermediate': '3 sets of 15',
        'advanced': '4 sets of 20',
        'gender_focus': 'any',
      },
      {
        'name': 'Lunges',
        'beginner': '2 sets of 8 per leg',
        'intermediate': '3 sets of 10 per leg',
        'advanced': '3 sets of 12 per leg',
        'gender_focus': 'any',
      },
      {
        'name': 'Plank',
        'beginner': '3 sets of 20 seconds',
        'intermediate': '3 sets of 40 seconds',
        'advanced': '3 sets of 60 seconds',
        'gender_focus': 'any',
      },
      {
        'name': 'Mountain Climbers',
        'beginner': '2 sets of 10 per leg',
        'intermediate': '3 sets of 15 per leg',
        'advanced': '3 sets of 20 per leg',
        'gender_focus': 'any',
      },
      {
        'name': 'Glute Bridges',
        'beginner': '2 sets of 10',
        'intermediate': '3 sets of 15',
        'advanced': '3 sets of 20',
        'gender_focus': 'female',
      },
      {
        'name': 'Pull-ups',
        'beginner': '2 sets of 3-5',
        'intermediate': '3 sets of 5-8',
        'advanced': '3 sets of 8-12',
        'gender_focus': 'male',
      },
      {
        'name': 'Assisted Pull-ups',
        'beginner': '2 sets of 5',
        'intermediate': '3 sets of 8',
        'advanced': '3 sets of 10',
        'gender_focus': 'female',
      },
    ],
    'strength_equipment': [
      {
        'name': 'Dumbbell Curls',
        'beginner': '2 sets of 8',
        'intermediate': '3 sets of 10',
        'advanced': '3 sets of 12',
        'gender_focus': 'male',
      },
      {
        'name': 'Dumbbell Rows',
        'beginner': '2 sets of 8',
        'intermediate': '3 sets of 10',
        'advanced': '3 sets of 12',
        'gender_focus': 'any',
      },
      {
        'name': 'Dumbbell Shoulder Press',
        'beginner': '2 sets of 8',
        'intermediate': '3 sets of 10',
        'advanced': '3 sets of 12',
        'gender_focus': 'any',
      },
      {
        'name': 'Resistance Band Pulls',
        'beginner': '2 sets of 10',
        'intermediate': '3 sets of 12',
        'advanced': '3 sets of 15',
        'gender_focus': 'any',
      },
    ],
    'strength_gym': [
      {
        'name': 'Bench Press',
        'beginner': '2 sets of 8',
        'intermediate': '3 sets of 10',
        'advanced': '4 sets of 12',
        'gender_focus': 'any',
      },
      {
        'name': 'Lat Pulldowns',
        'beginner': '2 sets of 8',
        'intermediate': '3 sets of 10',
        'advanced': '3 sets of 12',
        'gender_focus': 'any',
      },
      {
        'name': 'Leg Press',
        'beginner': '2 sets of 10',
        'intermediate': '3 sets of 12',
        'advanced': '4 sets of 15',
        'gender_focus': 'any',
      },
      {
        'name': 'Cable Rows',
        'beginner': '2 sets of 8',
        'intermediate': '3 sets of 10',
        'advanced': '3 sets of 12',
        'gender_focus': 'any',
      },
    ],
    'core': [
      {
        'name': 'Crunches',
        'beginner': '2 sets of 10',
        'intermediate': '3 sets of 15',
        'advanced': '3 sets of 20',
        'gender_focus': 'any',
      },
      {
        'name': 'Bicycle Crunches',
        'beginner': '2 sets of 10',
        'intermediate': '3 sets of 15',
        'advanced': '3 sets of 20',
        'gender_focus': 'any',
      },
      {
        'name': 'Russian Twists',
        'beginner': '2 sets of 10 per side',
        'intermediate': '3 sets of 15 per side',
        'advanced': '3 sets of 20 per side',
        'gender_focus': 'any',
      },
      {
        'name': 'Leg Raises',
        'beginner': '2 sets of 8',
        'intermediate': '3 sets of 12',
        'advanced': '3 sets of 15',
        'gender_focus': 'any',
      },
    ],
    'flexibility': [
      {
        'name': 'Full Body Stretching',
        'beginner': '10 minutes',
        'intermediate': '15 minutes',
        'advanced': '20 minutes',
        'gender_focus': 'any',
      },
      {
        'name': 'Yoga Session',
        'beginner': '15 minutes',
        'intermediate': '30 minutes',
        'advanced': '45 minutes',
        'gender_focus': 'any',
      },
      {
        'name': 'Pilates',
        'beginner': '15 minutes',
        'intermediate': '30 minutes',
        'advanced': '45 minutes',
        'gender_focus': 'any',
      },
    ],
    'rest': [
      {
        'name': 'Active Recovery - Light Walking',
        'beginner': '10 minutes',
        'intermediate': '15 minutes',
        'advanced': '20 minutes',
        'gender_focus': 'any',
      },
      {
        'name': 'Light Stretching',
        'beginner': '10 minutes',
        'intermediate': '15 minutes',
        'advanced': '20 minutes',
        'gender_focus': 'any',
      },
      {
        'name': 'Rest Day',
        'beginner': 'Complete rest',
        'intermediate': 'Complete rest',
        'advanced': 'Complete rest',
        'gender_focus': 'any',
      },
    ],
  };

  Future<WorkoutPlan> generateWorkoutPlan(UserProfile profile) async {
    // Simulate network delay for a more realistic experience
    await Future.delayed(Duration(seconds: 1));

    // Generate workout plan based on user profile
    return _generatePersonalizedPlan(profile);
  }

  // Generate a personalized plan based on user profile
  WorkoutPlan _generatePersonalizedPlan(UserProfile profile) {
    final plan = <String, List<String>>{};

    // Determine intensity level from fitness level
    String intensityLevel = profile.fitnessLevel.toLowerCase();
    if (intensityLevel != 'beginner' &&
        intensityLevel != 'intermediate' &&
        intensityLevel != 'advanced') {
      intensityLevel = 'intermediate'; // Default fallback
    }

    // Determine equipment access
    bool hasEquipment =
        !profile.equipment.toLowerCase().contains('no equipment');
    bool hasGymAccess = profile.equipment.toLowerCase().contains('gym');

    // Determine focus areas based on goal
    bool focusStrength = profile.fitnessGoal.toLowerCase().contains('muscle');
    bool focusCardio =
        profile.fitnessGoal.toLowerCase().contains('cardio') ||
        profile.fitnessGoal.toLowerCase().contains('weight');
    bool focusFlex = profile.fitnessGoal.toLowerCase().contains('flexibility');

    // Determine gender preference for exercises
    String gender = profile.gender.toLowerCase();

    // Get workout days per week
    int workoutDays = profile.workoutDaysPerWeek;

    // Build workout plan based on days per week
    if (workoutDays >= 1) {
      plan['Day 1'] = _buildStrengthDay(
        intensityLevel,
        hasEquipment,
        hasGymAccess,
        gender,
      );
    }

    if (workoutDays >= 2) {
      plan['Day 2'] = _buildCardioDay(intensityLevel, focusCardio, gender);
    }

    if (workoutDays >= 3) {
      plan['Day 3'] =
          focusFlex
              ? _buildFlexibilityDay(intensityLevel, gender)
              : _buildRestDay(intensityLevel, focusCardio);
    }

    if (workoutDays >= 4) {
      plan['Day 4'] = _buildCoreDay(intensityLevel, hasEquipment, gender);
    }

    if (workoutDays >= 5) {
      plan['Day 5'] = _buildMixedDay(
        intensityLevel,
        hasEquipment,
        hasGymAccess,
        focusCardio,
        gender,
      );
    }

    if (workoutDays >= 6) {
      plan['Day 6'] =
          focusStrength
              ? _buildStrengthDay(
                intensityLevel,
                hasEquipment,
                hasGymAccess,
                gender,
              )
              : _buildCardioDay(intensityLevel, focusCardio, gender);
    }

    if (workoutDays >= 7) {
      plan['Day 7'] = _buildRestDay(intensityLevel, focusCardio);
    }

    return WorkoutPlan(plan: plan);
  }

  // Build a strength-focused workout
  List<String> _buildStrengthDay(
    String intensityLevel,
    bool hasEquipment,
    bool hasGymAccess,
    String gender,
  ) {
    final workout = <String>[];

    // Add cardio warm-up
    workout.add(_getRandomExercise('cardio', intensityLevel, gender));

    // Add strength exercises based on equipment
    if (hasGymAccess) {
      workout.addAll(
        _getMultipleExercises('strength_gym', 3, intensityLevel, gender),
      );
    } else if (hasEquipment) {
      workout.addAll(
        _getMultipleExercises('strength_equipment', 3, intensityLevel, gender),
      );
    } else {
      workout.addAll(
        _getMultipleExercises('strength_bodyweight', 4, intensityLevel, gender),
      );
    }

    // Add core exercise
    workout.add(_getRandomExercise('core', intensityLevel, gender));

    // Add cooldown stretch
    workout.add('Cooldown: 5 minute stretching');

    return workout;
  }

  // Build a cardio-focused workout
  List<String> _buildCardioDay(
    String intensityLevel,
    bool focusCardio,
    String gender,
  ) {
    final workout = <String>[];

    // More cardio if it's a focus area
    int cardioCount = focusCardio ? 4 : 2;
    workout.addAll(
      _getMultipleExercises('cardio', cardioCount, intensityLevel, gender),
    );

    // Add some bodyweight exercises
    workout.addAll(
      _getMultipleExercises('strength_bodyweight', 2, intensityLevel, gender),
    );

    // Add cooldown
    workout.add('Cooldown: 5 minute stretching');

    return workout;
  }

  // Build a core-focused workout
  List<String> _buildCoreDay(
    String intensityLevel,
    bool hasEquipment,
    String gender,
  ) {
    final workout = <String>[];

    // Add warm-up
    workout.add(_getRandomExercise('cardio', intensityLevel, gender));

    // Add core exercises
    workout.addAll(_getMultipleExercises('core', 4, intensityLevel, gender));

    // Add some strength
    if (hasEquipment) {
      workout.addAll(
        _getMultipleExercises('strength_equipment', 2, intensityLevel, gender),
      );
    } else {
      workout.addAll(
        _getMultipleExercises('strength_bodyweight', 2, intensityLevel, gender),
      );
    }

    // Add cooldown
    workout.add('Cooldown: 5 minute stretching');

    return workout;
  }

  // Build a flexibility-focused workout
  List<String> _buildFlexibilityDay(String intensityLevel, String gender) {
    final workout = <String>[];

    // Add warm-up
    workout.add(_getRandomExercise('cardio', intensityLevel, gender));

    // Add flexibility exercises
    workout.addAll(
      _getMultipleExercises('flexibility', 2, intensityLevel, gender),
    );

    // Add some core
    workout.add(_getRandomExercise('core', intensityLevel, gender));

    return workout;
  }

  // Build a mixed workout
  List<String> _buildMixedDay(
    String intensityLevel,
    bool hasEquipment,
    bool hasGymAccess,
    bool focusCardio,
    String gender,
  ) {
    final workout = <String>[];

    // Add cardio
    workout.addAll(_getMultipleExercises('cardio', 2, intensityLevel, gender));

    // Add strength
    if (hasGymAccess) {
      workout.addAll(
        _getMultipleExercises('strength_gym', 2, intensityLevel, gender),
      );
    } else if (hasEquipment) {
      workout.addAll(
        _getMultipleExercises('strength_equipment', 2, intensityLevel, gender),
      );
    } else {
      workout.addAll(
        _getMultipleExercises('strength_bodyweight', 2, intensityLevel, gender),
      );
    }

    // Add core
    workout.add(_getRandomExercise('core', intensityLevel, gender));

    // Add cooldown
    workout.add('Cooldown: 5 minute stretching');

    return workout;
  }

  // Build a rest day
  List<String> _buildRestDay(String intensityLevel, bool focusCardio) {
    final workout = <String>[];
    workout.add('Rest Day: Focus on recovery');
    if (focusCardio) {
      workout.add('Optional: 10-15 minute light walk');
    }
    workout.add('Stay hydrated and get proper sleep');
    return workout;
  }

  // Get exercises considering gender preference
  String _getRandomExercise(
    String category,
    String intensityLevel,
    String gender,
  ) {
    final exercises = _exerciseDatabase[category] ?? [];
    if (exercises.isEmpty) return 'No exercise available';

    // Filter exercises based on gender
    final filteredExercises =
        exercises.where((exercise) {
          final genderFocus = exercise['gender_focus'] as String? ?? 'any';
          return genderFocus == 'any' ||
              genderFocus.toLowerCase() == gender.toLowerCase();
        }).toList();

    // If no gender-specific exercises are available, use any exercise
    final selectedExercises =
        filteredExercises.isEmpty ? exercises : filteredExercises;

    // Get a random exercise
    selectedExercises.shuffle();
    final exercise = selectedExercises.first;

    // Format the exercise with appropriate intensity
    return '${exercise['name']}: ${exercise[intensityLevel]}';
  }

  // Get multiple unique exercises
  List<String> _getMultipleExercises(
    String category,
    int count,
    String intensityLevel,
    String gender,
  ) {
    final exercises = _exerciseDatabase[category] ?? [];
    if (exercises.isEmpty) return ['No exercises available'];

    // Filter exercises based on gender
    final filteredExercises =
        exercises.where((exercise) {
          final genderFocus = exercise['gender_focus'] as String? ?? 'any';
          return genderFocus == 'any' ||
              genderFocus.toLowerCase() == gender.toLowerCase();
        }).toList();

    // If no gender-specific exercises are available, use any exercise
    final selectedExercises =
        filteredExercises.isEmpty ? exercises : filteredExercises;

    // Shuffle to randomize
    selectedExercises.shuffle();

    // Take up to count exercises or all available if less than count
    final finalCount =
        count > selectedExercises.length ? selectedExercises.length : count;

    return List.generate(finalCount, (index) {
      final exercise = selectedExercises[index];
      return '${exercise['name']}: ${exercise[intensityLevel]}';
    });
  }
}
