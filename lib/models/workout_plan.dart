class WorkoutPlan {
  final Map<String, List<String>> plan;

  WorkoutPlan({required this.plan});

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    final planData = json['plan'] as Map<String, dynamic>;
    final workoutPlan = <String, List<String>>{};

    planData.forEach((day, exercises) {
      workoutPlan[day] = List<String>.from(exercises);
    });

    return WorkoutPlan(plan: workoutPlan);
  }
}
