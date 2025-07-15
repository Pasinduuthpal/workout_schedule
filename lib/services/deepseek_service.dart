import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_profile.dart';
import '../models/workout_plan.dart';
import 'package:flutter/foundation.dart';

class AnthropicService {
  static const String _apiUrl = 'https://api.anthropic.com/v1/messages';
  static const String _apiKey =
      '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';
  static const String _anthropicVersion = '2023-06-01'; // Anthropic API version

  Future<WorkoutPlan> generateWorkoutPlan(UserProfile profile) async {
    try {
      // Create prompt for Claude
      final prompt =
          "Create a 7-day workout plan for a ${profile.age}-year-old person "
          "who is a ${profile.fitnessLevel} looking to ${profile.fitnessGoal} "
          "with access to ${profile.equipment}. Give each day's workout in bullet points. "
          "Format the response as a JSON with the following structure: "
          "{'plan': {'Day 1': ['exercise 1', 'exercise 2', ...], 'Day 2': [...], ...}}";

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'X-API-Key': _apiKey,
          'anthropic-version': _anthropicVersion,
        },
        body: jsonEncode({
          'model': 'claude-3-opus-20240229',
          'messages': [
            {
              'role': 'user',
              'content':
                  "You are a fitness expert assistant that creates personalized workout plans. "
                  "Always respond with structured JSON data only without any additional text.\n\n"
                  "$prompt",
            },
          ],
          'max_tokens': 1000,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'][0]['text'];

        // Parse the JSON content from the response
        // Claude might wrap the JSON in markdown code blocks - handle that
        String jsonString = content;
        if (content.contains('```json')) {
          // Extract JSON from markdown code blocks
          final start = content.indexOf('```json') + 7;
          final end = content.lastIndexOf('```');
          jsonString = content.substring(start, end).trim();
        } else if (content.contains('```')) {
          // Generic code block without language specified
          final start = content.indexOf('```') + 3;
          final end = content.lastIndexOf('```');
          jsonString = content.substring(start, end).trim();
        }

        final planData = jsonDecode(jsonString);
        return WorkoutPlan.fromJson(planData);
      } else {
        // Log the error for debugging
        debugPrint('API call failed with status: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');

        return _generatePersonalizedMockPlan(profile);
      }
    } catch (e) {
      debugPrint('Error generating workout plan: $e');
      return _generatePersonalizedMockPlan(profile);
    }
  }

  // Generate a slightly personalized mock plan based on user profile
  WorkoutPlan _generatePersonalizedMockPlan(UserProfile profile) {
    final plan = <String, List<String>>{};

    // Adjust intensity based on fitness level
    String intensity =
        profile.fitnessLevel == 'Beginner'
            ? 'light'
            : (profile.fitnessLevel == 'Intermediate' ? 'moderate' : 'intense');

    // Adjust exercises based on goals
    bool focusStrength = profile.fitnessGoal.contains('muscle');
    bool focusCardio =
        profile.fitnessGoal.contains('cardio') ||
        profile.fitnessGoal.contains('weight');
    bool focusFlex = profile.fitnessGoal.contains('flexibility');

    // Adjust based on equipment
    bool hasEquipment = !profile.equipment.contains('No equipment');
    bool hasFullGym = profile.equipment.contains('Full gym');

    // Create the plan
    plan['Day 1'] = [
      'Push-ups: ${focusStrength ? 4 : 3} sets of ${intensity == 'light' ? 8 : (intensity == 'moderate' ? 12 : 15)} reps',
      'Squats: 3 sets of ${intensity == 'light' ? 10 : (intensity == 'moderate' ? 15 : 20)} reps',
      'Plank: 3 sets of ${intensity == 'light' ? 30 : (intensity == 'moderate' ? 45 : 60)} seconds',
      if (hasEquipment) 'Dumbbell curls: 3 sets of 12 reps',
    ];

    plan['Day 2'] = [
      focusCardio
          ? 'Jogging: ${intensity == 'light' ? 15 : (intensity == 'moderate' ? 25 : 35)} minutes'
          : 'Brisk walking: 20 minutes',
      'Lunges: 3 sets of ${intensity == 'light' ? 8 : 12} per leg',
      'Sit-ups: 3 sets of ${intensity == 'light' ? 10 : (intensity == 'moderate' ? 15 : 20)} reps',
      if (hasFullGym) 'Lat pulldowns: 3 sets of 12 reps',
    ];

    plan['Day 3'] =
        focusFlex
            ? ['Yoga session: 30 minutes', 'Deep stretching: 15 minutes']
            : ['Rest day - Light stretching for 15 minutes'];

    plan['Day 4'] = [
      'Jumping jacks: 3 sets of ${intensity == 'light' ? 15 : (intensity == 'moderate' ? 20 : 30)} reps',
      'Mountain climbers: 3 sets of ${intensity == 'light' ? 10 : 15} reps per leg',
      'Bicycle crunches: 3 sets of ${intensity == 'light' ? 10 : (intensity == 'moderate' ? 15 : 20)} reps',
      if (hasEquipment) 'Resistance band pulls: 3 sets of 15 reps',
    ];

    plan['Day 5'] = [
      focusCardio
          ? 'Jog/Walk intervals: ${intensity == 'light' ? 20 : 30} minutes'
          : 'Brisk walking: 25 minutes',
      hasEquipment
          ? 'Dumbbell rows: 3 sets of 10 reps'
          : 'Bodyweight rows: 3 sets of 8 reps',
      'Glute bridges: 3 sets of 12 reps',
      if (hasFullGym) 'Leg press: 3 sets of 12 reps',
    ];

    plan['Day 6'] = [
      'Burpees: ${intensity == 'light' ? 2 : 3} sets of ${intensity == 'light' ? 6 : (intensity == 'moderate' ? 8 : 12)} reps',
      'Reverse lunges: 3 sets of 10 per leg',
      'Russian twists: 3 sets of ${intensity == 'light' ? 10 : 15} per side',
      if (hasEquipment) 'Dumbbell shoulder press: 3 sets of 12 reps',
    ];

    plan['Day 7'] =
        focusFlex
            ? ['Full yoga session: 45 minutes']
            : [
              'Rest day - ${focusCardio ? 'Light walking for 15 minutes' : 'Light stretching for 20 minutes'}',
            ];

    return WorkoutPlan(plan: plan);
  }

  // Basic fallback mock data
  //   WorkoutPlan _getMockWorkoutPlan() {
  //     return WorkoutPlan(
  //       plan: {
  //         'Day 1': [
  //           'Push-ups: 3 sets of 10 reps',
  //           'Squats: 3 sets of 12 reps',
  //           'Plank: 3 sets of 30 seconds',
  //         ],
  //         'Day 2': [
  //           'Jogging: 20 minutes',
  //           'Lunges: 3 sets of 10 per leg',
  //           'Sit-ups: 3 sets of 15 reps',
  //         ],
  //         'Day 3': ['Rest day - Light stretching for 15 minutes'],
  //         'Day 4': [
  //           'Jumping jacks: 3 sets of 20 reps',
  //           'Mountain climbers: 3 sets of 15 reps per leg',
  //           'Bicycle crunches: 3 sets of 12 reps',
  //         ],
  //         'Day 5': [
  //           'Jog/Walk: 25 minutes',
  //           'Bodyweight rows: 3 sets of 8 reps',
  //           'Glute bridges: 3 sets of 12 reps',
  //         ],
  //         'Day 6': [
  //           'Burpees: 3 sets of 8 reps',
  //           'Reverse lunges: 3 sets of 10 per leg',
  //           'Russian twists: 3 sets of 15 per side',
  //         ],
  //         'Day 7': ['Rest day - Light yoga for 20 minutes'],
  //       },
  //     );
  //   }
  // }
}
