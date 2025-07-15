class UserProfile {
  final String name;
  final int age;
  final String gender;
  final String fitnessLevel;
  final String fitnessGoal;
  final String equipment;
  final int workoutDaysPerWeek;

  UserProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.fitnessLevel,
    required this.fitnessGoal,
    required this.equipment,
    required this.workoutDaysPerWeek,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'fitnessLevel': fitnessLevel,
      'fitnessGoal': fitnessGoal,
      'equipment': equipment,
      'workoutDaysPerWeek': workoutDaysPerWeek,
    };
  }
}
